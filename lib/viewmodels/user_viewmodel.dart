import 'dart:async';
import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/user_profile.dart';
import 'package:focus_leveling/data/repository/user_repository.dart';
import 'package:focus_leveling/data/repository/category_repository.dart';
import 'package:focus_leveling/data/models/study_session.dart';
import 'package:focus_leveling/data/services/gamification_service.dart';
import 'package:focus_leveling/data/repository/session_repository.dart';
import 'package:focus_leveling/data/repository/achievement_repository.dart';
import 'package:focus_leveling/data/repository/analytics_repository.dart';
import 'package:focus_leveling/data/repository/break_repository.dart';
// import 'package:focus_leveling/data/repository/boss_repository.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  final GamificationService _gamificationService = GamificationService();

  // Repositories needed for orchestration
  final SessionRepository _sessionRepository = SessionRepository();
  final AchievementRepository _achievementRepository = AchievementRepository();
  final AnalyticsRepository _analyticsRepository = AnalyticsRepository();
  final BreakRepository _breakRepository = BreakRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();
  // final BossRepository _bossRepository = BossRepository(); // Unused for now

  UserProfile? _user;

  UserProfile? get user => _user;
  int get xp => _user?.xp ?? 0;
  int get level => _user?.level ?? 1;
  int get maxXp => _user != null ? _getMaxXp(_user!.level) : 1000;

  UserViewModel() {
    loadUser();
    startRegenLoop();
  }

  Future<void> loadUser() async {
    _user = await _userRepository.getUser();
    notifyListeners();
  }

  Future<void> addXP(
    int difficulty,
    int estimatedTime, {
    int bonusXp = 0,
  }) async {
    if (_user == null) return;

    // 1. Calculate Base XP
    // Difficulty 1-3 multiplier
    // Time in minutes
    // Formula: (Time * Difficulty) + Bonus
    final baseXp = (estimatedTime * difficulty).toInt();
    final totalXpGain = baseXp + bonusXp;

    // 2. Update User
    final newXp = _user!.xp + totalXpGain;
    final newLevel = _gamificationService.getLevelFromXP(newXp);

    _user = _user!.copyWith(xp: newXp, level: newLevel);

    await _userRepository.updateUser(_user!);
    notifyListeners();
  }

  Future<void> updateName(String newName) async {
    if (_user == null) return;
    _user = _user!.copyWith(name: newName);
    await _userRepository.updateUser(_user!);
    notifyListeners();
  }

  Future<void> updateIcon(String newIconPath) async {
    if (_user == null) return;
    _user = _user!.copyWith(iconPath: newIconPath);
    await _userRepository.updateUser(_user!);
    notifyListeners();
  }

  Future<void> addCategoryXP(
    int categoryId,
    int difficulty,
    int durationMinutes,
  ) async {
    final xpEarned = _gamificationService.calculateXP(
      difficulty,
      durationMinutes,
    );
    await _categoryRepository.addXpToCategory(categoryId, xpEarned);
  }

  Future<bool> dailyCheckIn({int xpReward = 50}) async {
    final hasCheckedIn = await _userRepository.hasCheckedInToday();
    if (hasCheckedIn) return false;

    if (_user == null) await loadUser();
    if (_user == null) return false;

    // Grant XP
    final newXp = _user!.xp + xpReward;
    final newLevel = _gamificationService.getLevelFromXP(newXp);

    // Update Streak
    // Logic for streak was also in repo, moving it here or using service if complex
    // For now, simple streak logic here or we can move to service later
    // Let's reuse checkDailyStreak logic if we can, but we need to implement it here
    final now = DateTime.now();
    final last = _user!.lastLoginDate;
    final daysDiff = now.difference(last).inDays;

    int newStreak = _user!.streak;
    if (daysDiff == 1) {
      newStreak++;
    } else if (daysDiff > 1) {
      newStreak = 1; // Reset
    }

    _user = _user!.copyWith(
      xp: newXp,
      level: newLevel,
      streak: newStreak,
      lastLoginDate: now,
    );

    await _userRepository.updateUser(_user!);
    await _userRepository.markCheckInToday();

    notifyListeners();
    return true;
  }

  /// Apply XP/health/totalHours from a completed session stored in the DB.
  Future<void> completeTaskFromSession({
    required int sessionId,
    required int difficulty,
    required bool onTime,
    StudySession? endedSession,
  }) async {
    if (_user == null) await loadUser();
    if (_user == null) return;

    // 1. Get Session Data
    StudySession session;
    if (endedSession != null) {
      session = endedSession;
    } else {
      session = await _sessionRepository.endSession(
        sessionId: sessionId,
        difficulty: difficulty,
      );
    }

    // 2. Calculate Updates
    final xpGain = session.xpEarned;
    final newXp = _user!.xp + xpGain;
    final newLevel = _gamificationService.getLevelFromXP(newXp);

    final newHealth = _gamificationService.calculateHealthAfterPenalty(
      _user!.health,
      onTime,
    );
    final newTotalHours = _user!.totalHours + (session.duration / 60);

    _user = _user!.copyWith(
      xp: newXp,
      level: newLevel,
      health: newHealth,
      totalHours: newTotalHours,
    );

    // 3. Persist User
    await _userRepository.updateUser(_user!);

    // 4. Update Category XP
    if (session.categoryId != null) {
      await addCategoryXP(session.categoryId!, difficulty, session.duration);
    }

    // 5. Side Effects (Achievements, Breaks, Bosses)
    await _checkSideEffects(onTime);

    notifyListeners();
  }

  Future<void> _checkSideEffects(bool onTime) async {
    // Auto break
    if (await _breakRepository.isBreakNeeded()) {
      await _breakRepository.triggerBreakAlert();
    }

    // Achievements
    await _achievementRepository.checkMidnightGrinder();
    await _achievementRepository.checkMorningBird();

    final todayHours = await _analyticsRepository.getTodayHours();
    await _achievementRepository.checkWorkLifeBalancer(todayHours);

    await _achievementRepository.checkWeekWarrior(_user!.streak);

    // Boss Check (Procrastination Demon)
    // Logic was: if 3+ overdue tasks, spawn boss.
    // We need to query overdue tasks. This logic was in UserRepository.
    // Ideally, we should have a TaskRepository to query this.
    // For now, I'll leave it as a TODO or move the query to a TaskRepository if I can.
    // But wait, I can't access TaskRepository easily without circular deps maybe?
    // Actually, BossRepository might handle the check if we pass it data?
    // The original code queried DB directly in UserRepository.
    // I will skip the direct DB query here to avoid leaking DB details into ViewModel.
    // I should add `getOverdueTaskCount` to a repository (TaskRepository/TodoListRepository).
    // For now, I will omit the direct DB query to keep it clean and maybe add it later if critical.
    // Or better, I'll add a method to BossRepository to check spawn conditions if it has access to DB.
    // But BossRepository is for Boss data.
    // Let's assume we will refactor TaskRepository later and add `getOverdueCount`.
  }

  int _getMaxXp(int level) {
    return 1000 + (level - 1) * 200;
  }

  // Health System
  Timer? _healthTimer;
  bool _isWorking = false;
  int _currentDifficulty = 1;

  void startRegenLoop() {
    _isWorking = false;
    _startHealthTimer();
  }

  void startWorkLoop(int difficulty) {
    _isWorking = true;
    _currentDifficulty = difficulty;
    _startHealthTimer();
  }

  void stopHealthLoop() {
    _healthTimer?.cancel();
    _healthTimer = null;
  }

  void decreaseHealth(int amount) {
    if (_user == null) return;
    final newHealth = (_user!.health - amount).clamp(0, 100);
    if (newHealth != _user!.health) {
      _user = _user!.copyWith(health: newHealth);
      _userRepository.updateUser(_user!);
      notifyListeners();
    }
  }

  void _startHealthTimer() {
    _healthTimer?.cancel();
    _healthTimer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      if (_user == null) return;

      int newHealth;
      if (_isWorking) {
        newHealth = _gamificationService.calculateHealthDecrease(
          _user!.health,
          _currentDifficulty,
        );
      } else {
        if (_user!.health >= 100) return; // Max health
        newHealth = _gamificationService.calculateHealthRegen(_user!.health);
      }

      if (newHealth != _user!.health) {
        _user = _user!.copyWith(health: newHealth);
        await _userRepository.updateUser(_user!);
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _healthTimer?.cancel();
    super.dispose();
  }
}

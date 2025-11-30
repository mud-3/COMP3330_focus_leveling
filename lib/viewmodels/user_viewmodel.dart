/// User ViewModel
///
/// Manages user profile state and coordinates all user-related operations.
/// Acts as the central orchestrator for XP, levels, health, and achievements.
///
/// **Key Responsibilities**:
/// - User profile state management
/// - XP and level progression
/// - Health system (regeneration and depletion)
/// - Daily check-in and streak tracking
/// - Session completion coordination
/// - Achievement triggers
/// - Category XP distribution
///
/// **Health System**:
/// - Regenerates slowly when not working
/// - Depletes during work sessions based on difficulty
/// - Updates every minute via timer
///
/// **XP Calculation**:
/// - Base XP = estimatedTime × difficulty × 5
/// - Additional bonus XP can be awarded
/// - Level calculated from total XP
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/user_profile.dart';
import 'package:focus_leveling/data/repository/user_repository.dart';
import 'package:focus_leveling/data/repository/category_repository.dart';
import 'package:focus_leveling/data/models/study_session.dart';
import 'package:focus_leveling/data/services/gamification_service.dart';
import 'package:focus_leveling/data/repository/session_repository.dart';
import 'package:focus_leveling/data/repository/break_repository.dart';
import 'package:focus_leveling/data/repository/boss_repository.dart';

import 'package:focus_leveling/data/repository/task_repository.dart';
import 'package:focus_leveling/utils/test_data_generator.dart';
import 'package:focus_leveling/data/database/database_helper.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  final GamificationService _gamificationService = GamificationService();

  // Repositories needed for orchestration
  final SessionRepository _sessionRepository = SessionRepository();
  final BreakRepository _breakRepository = BreakRepository();
  final CategoryRepository _categoryRepository = CategoryRepository();

  UserProfile? _user;

  UserProfile? get user => _user;
  int get xp => _user?.xp ?? 0;
  int get level => _user?.level ?? 1;
  int get maxXp => _user != null ? _getMaxXp(_user!.level) : 100;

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
    final baseXp = (estimatedTime * difficulty * 5).toInt();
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
  }

  int _getMaxXp(int level) {
    return 500 + (level - 1) * 200;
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

  Future<void> toggleNotifications(bool enabled) async {
    if (_user == null) return;
    _user = _user!.copyWith(notificationsEnabled: enabled);
    await _userRepository.updateUser(_user!);
    notifyListeners();
  }

  /// Resets all data in the database.
  ///
  /// This method:
  /// 1. Clears all data from the database
  /// 2. Reloads user profile (defaults to new user)
  /// 3. Notifies listeners
  ///
  /// **Important**: The UI layer should refresh all other ViewModels
  /// (tasks, categories, bosses, analytics) after calling this method.
  ///
  /// Usage:
  /// ```dart
  /// await userVM.resetAllData();
  /// // Then refresh other ViewModels in UI layer
  /// await taskVM.loadTodos();
  /// await categoryVM.loadCategories();
  /// // etc.
  /// ```
  Future<void> resetAllData() async {
    // 1. Reset Database
    await DatabaseHelper.instance.resetDatabase();

    // 2. Reload User (will be default)
    await loadUser();

    // 3. Notify
    notifyListeners();
  }

  /// Generates test data for development and testing.
  ///
  /// Creates:
  /// - 60 days of past sessions with realistic work patterns
  /// - 9 upcoming tasks with varied difficulty/time
  /// - COMP3330 boss with 6 milestones
  ///
  /// **Important**: The UI layer should refresh all other ViewModels
  /// (tasks, categories, bosses, analytics) after calling this method.
  ///
  /// Usage:
  /// ```dart
  /// await userVM.generateTestData();
  /// // Then refresh other ViewModels in UI layer
  /// await taskVM.loadTodos();
  /// await categoryVM.loadCategories();
  /// // etc.
  /// ```
  Future<void> generateTestData() async {
    final generator = TestDataGenerator(
      taskRepo: TaskRepository(),
      sessionRepo: _sessionRepository,
      userRepo: _userRepository,
      categoryRepo: _categoryRepository,
      bossRepo: BossRepository(),
    );
    await generator.generateTestData();
    await loadUser(); // Reload to reflect XP changes
  }

  @override
  void dispose() {
    _healthTimer?.cancel();
    super.dispose();
  }
}

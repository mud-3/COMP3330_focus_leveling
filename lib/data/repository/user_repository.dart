import 'package:focus_leveling/data/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/study_session.dart';
import '../models/user_profile.dart';
import 'achievement_repository.dart';
import 'analytics_repository.dart';
import 'break_repository.dart';
import 'session_repository.dart';
import 'boss_repository.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<UserProfile> getUser() async {
    final map = await _dbHelper.getUserProfile();
    if (map == null) {
      // Create default user
      final defaultUser = UserProfile(
        id: 1,
        name: 'Student',
        level: 1,
        xp: 0,
        health: 100,
        streak: 0,
        totalHours: 0.0,
        lastLoginDate: DateTime.now(),
      );
      await _dbHelper.updateUserProfile(defaultUser.toMap());
      return defaultUser;
    }
    return UserProfile.fromMap(map);
  }

  Future<void> updateUser(UserProfile user) async {
    await _dbHelper.updateUserProfile(user.toMap());
  }

  Future<UserProfile> addXP(int difficulty, int minutes) async {
    var user = await getUser();
    final xpGain = calculateXP(difficulty, minutes);
    final newXp = user.xp + xpGain;
    final newLevel = getLevelFromXP(newXp);

    user = user.copyWith(
      xp: newXp,
      level: newLevel,
    );

    await updateUser(user);
    return user;
  }
  // XP Calculation
  int calculateXP(int difficulty, int minutes) {
    return difficulty * minutes ~/ 10; // e.g., Hard (3) x 60min = 18 XP
  }

  int getLevelFromXP(int xp) {
    return 1 + (xp ~/ 100); // Level 2 at 100 XP
  }
  // HEALTH: Reduce health on task start
  Future<UserProfile> consumeHealth(int amount) async {
    var user = await getUser();
    final newHealth = (user.health - amount).clamp(0, 100);

    user = user.copyWith(health: newHealth);
    await updateUser(user);
    return user;
  }

  // HEALTH: Restore on break
  Future<UserProfile> restoreHealth(int amount) async {
    var user = await getUser();
    final newHealth = (user.health + amount).clamp(0, 100);

    user = user.copyWith(health: newHealth);
    await updateUser(user);
    return user;
  }

  // STREAK: Check daily login
  Future<UserProfile> checkDailyStreak() async {
    var user = await getUser();
    final now = DateTime.now();
    final last = user.lastLoginDate;
    final daysDiff = now.difference(last).inDays;

    int newStreak = user.streak;

    if (daysDiff == 1) {
      newStreak++;
    } else if (daysDiff > 1) {
      newStreak = 1; // Reset
    }

    user = user.copyWith(
      streak: newStreak,
      lastLoginDate: now,
    );

    await updateUser(user);
    return user;
  }
  // Add XP + Health + Hours
  Future<UserProfile> completeTask({
    required int difficulty,
    required int minutes,
    required bool onTime,
  }) async {
    var user = await getUser();

    // XP
    final xpGain = calculateXP(difficulty, minutes);
    final newXp = user.xp + xpGain;
    final newLevel = getLevelFromXP(newXp);

    // Health penalty if late
    final healthPenalty = onTime ? 0 : 10;

    // Update
    user = user.copyWith(
      xp: newXp,
      level: newLevel,
      health: (user.health - healthPenalty).clamp(0, 100),
      totalHours: user.totalHours + (minutes / 60),
    );

    await updateUser(user);
    return user;
  }
  // Boss Check
  Future<void> checkProcrastinationBoss() async {
    final db = await _dbHelper.database;
    final now = DateTime
        .now()
        .millisecondsSinceEpoch;

    final overdueCount = Sqflite.firstIntValue(await db.rawQuery('''
    SELECT COUNT(*) FROM todos 
    WHERE deadline IS NOT NULL 
      AND deadline < ? 
      AND completed = 0
  ''', [now])) ?? 0;

    if (overdueCount >= 3) {
      final bossRepo = BossRepository();
      final boss = await bossRepo.getBoss('procrastination');
      if (boss == null || boss['defeated'] == 1) return;

      // Spawn boss fight!
      print("BOSS APPEARS: Procrastination Demon!");
    }
  }
  // Task Complete
  Future<UserProfile> completeTaskFromSession({
    required int sessionId,
    required int difficulty,
    required bool onTime,
    StudySession? endedSession,
  }) async {
    final sessionRepo = SessionRepository();
    // If an ended session is provided (from SessionViewModel.stopSession), use it
    // directly to avoid calling endSession twice and to keep XP/duration consistent.
    final session = endedSession ??
        await sessionRepo.endSession(sessionId: sessionId, difficulty: difficulty);

    var user = await getUser();

    final xpGain = session.xpEarned ?? 0;
    final newXp = user.xp + xpGain;
    final newLevel = getLevelFromXP(newXp);
    final healthPenalty = onTime ? 0 : 10;

    user = user.copyWith(
      xp: newXp,
      level: newLevel,
      health: (user.health - healthPenalty).clamp(0, 100),
      totalHours: user.totalHours + (session.duration / 60),
    );

    await updateUser(user);
    // Auto break if health < 30
    final breakRepo = BreakRepository();
    if (await breakRepo.isBreakNeeded()) {
      await breakRepo.triggerBreakAlert();
    }

    final achievementRepo = AchievementRepository();

    // Check time-based
    await achievementRepo.checkMidnightGrinder();
    await achievementRepo.checkMorningBird();

    // Check work-life balance
    final analyticsRepo = AnalyticsRepository();
    final todayHours = await analyticsRepo.getTodayHours();
    await achievementRepo.checkWorkLifeBalancer(todayHours);

    // Check streak
    await achievementRepo.checkWeekWarrior(user.streak);

    return user;
  }

  // Daily check-in: returns (success, updated user)
  Future<(bool, UserProfile)> dailyCheckIn({int xpReward = 50}) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final todayKey = now.toIso8601String().substring(0, 10);

    // Simple key-value table for app meta data
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_meta (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    final res = await db.query(
      'app_meta',
      where: 'key = ?',
      whereArgs: ['last_check_in'],
      limit: 1,
    );

    if (res.isNotEmpty && res.first['value'] == todayKey) {
      // Already checked in today
      final user = await getUser();
      return (false, user);
    }

    // Not checked in today: grant XP
    var user = await getUser();
    final newXp = user.xp + xpReward;
    final newLevel = getLevelFromXP(newXp);

    user = user.copyWith(
      xp: newXp,
      level: newLevel,
    );
    await updateUser(user);

    // Persist last check-in date
    final value = <String, Object?>{'key': 'last_check_in', 'value': todayKey};
    await db.insert(
      'app_meta',
      value,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return (true, user);
  }
}
/// Achievement Repository
///
/// Manages achievement tracking and unlocking.
/// Checks conditions and awards achievements based on user behavior.
///
/// **Key Responsibilities**:
/// - Retrieve all achievements
/// - Unlock achievements when conditions are met
/// - Check time-based achievements
/// - Track achievement progress
///
/// **Achievement Types**:
/// - **Time-based**: Based on session timing
///   - Midnight Grinder: Work between 0-6 AM
///   - Morning Bird: Work between 6-9 AM
///   - Night Owl: Work past 11 PM
/// - **Streak-based**: Consecutive days
/// - **Session-based**: Long study sessions
///
/// **Achievement Checking**:
/// - Called after each session completion
/// - Checks various conditions automatically
/// - Unlocks are permanent (once unlocked, stays unlocked)
///
/// **Usage**:
/// ```dart
/// final repo = AchievementRepository();
/// await repo.checkMorningBird(); // Checks and unlocks if eligible
/// final all = await repo.getAll(); // Get all achievements
/// ```
///
/// **Database**:
/// - Achievements stored with unlocked status
/// - Unlock timestamp recorded
import 'package:focus_leveling/data/database/database_helper.dart';
import '../models/achievement.dart';

class AchievementRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Achievement>> getAll() async {
    final maps = await _dbHelper.getAchievements();
    return maps.map((m) => Achievement.fromMap(m)).toList();
  }

  Future<void> unlock(String id) async {
    await _dbHelper.unlockAchievement(id);
  }

  // Check time-based achievements
  // Midnight Grinder (0–6 AM)
  Future<void> checkMidnightGrinder() async {
    final hour = DateTime.now().hour;
    if (hour >= 0 && hour < 6) {
      await unlock('midnight_grinder');
    }
  }

  // Morning Bird (6–9 AM)
  Future<void> checkMorningBird() async {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 9) {
      await unlock('morning_bird');
    }
  }

  // Work-Life Balancer (1–3h study today)
  Future<void> checkWorkLifeBalancer(double todayHours) async {
    if (todayHours >= 1.0 && todayHours <= 3.0) {
      await unlock('work_life_balancer');
    }
  }

  // 7-Day Streak
  Future<void> checkWeekWarrior(int streak) async {
    if (streak >= 7) {
      await unlock('week_warrior');
    }
  }
}

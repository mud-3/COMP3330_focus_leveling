import 'package:focus_leveling/data/local/database/database_helper.dart';
import '../model/achievement.dart';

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
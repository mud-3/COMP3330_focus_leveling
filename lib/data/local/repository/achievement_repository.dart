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
  Future<void> checkTimeAchievements(DateTime now) async {
    final hour = now.hour;

    if (hour >= 0 && hour < 6) {
      await unlock('midnight_grinder');
    } else if (hour >= 6 && hour < 9) {
      await unlock('morning_bird');
    }
  }

  // Check work-life balance (study < 3h/day)
  Future<void> checkWorkLifeBalance(double todayHours) async {
    if (todayHours >= 1 && todayHours <= 3) {
      await unlock('work_life_balancer');
    }
  }
}
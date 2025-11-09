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
}
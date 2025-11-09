import 'package:focus_leveling/data/local/database/database_helper.dart';

class WorldRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Map<String, dynamic>>> getAllZones() async {
    final db = await _db.database;
    return await db.query('world_zones');
  }

  Future<void> unlockZone(String id, int userLevel) async {
    final db = await _db.database;
    final zone = await db.query('world_zones', where: 'id = ?', whereArgs: [id]);
    if (zone.isEmpty) return;

    final minLevel = zone.first['min_level'] as int;
    if (userLevel >= minLevel) {
      await db.update('world_zones', {
        'unlocked': 1,
        'unlocked_at': DateTime.now().millisecondsSinceEpoch,
      }, where: 'id = ?', whereArgs: [id]);
    }
  }
}
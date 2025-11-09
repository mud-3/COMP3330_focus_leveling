import 'package:focus_leveling/data/local/database/database_helper.dart';

class WorldRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<List<Map<String, dynamic>>> getAllZones() async {
    final db = await _db.database;
    return await db.query('world_zones');
  }

  Future<void> unlockZoneIfEligible(int userLevel) async {
    final db = await _db.database;
    final zones = await getAllZones();

    for (var zone in zones) {
      final id = zone['id'] as String;
      final minLevel = zone['min_level'] as int;
      final isUnlocked = (zone['unlocked'] as int) == 1;

      if (userLevel >= minLevel && !isUnlocked) {
        await db.update(
          'world_zones',
          {'unlocked': 1, 'unlocked_at': DateTime.now().millisecondsSinceEpoch},
          where: 'id = ?',
          whereArgs: [id],
        );
        print("UNLOCKED ZONE: ${zone['name']}");
      }
    }
  }
}
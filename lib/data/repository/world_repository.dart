/// World Repository
///
/// Manages world zones/areas that unlock based on user level.
/// Part of the gamification system to provide progression goals.
///
/// **Key Responsibilities**:
/// - Retrieve all world zones
/// - Unlock zones when user reaches required level
/// - Check zone eligibility
///
/// **Zone System**:
/// - Each zone has a minimum level requirement
/// - Zones unlock automatically when user levels up
/// - Unlocked zones remain unlocked permanently
///
/// **Usage**:
/// ```dart
/// final repo = WorldRepository();
/// final zones = await repo.getAllZones();
/// await repo.unlockZoneIfEligible(userLevel: 5);
/// ```
///
/// **Note**: This is a future feature placeholder. Currently not fully
/// integrated into the main app flow. Zones can be used for:
/// - Visual progression rewards
/// - Themed work environments
/// - Milestone markers
import 'package:focus_leveling/data/database/database_helper.dart';

class WorldRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Retrieves all zones from the database.
  ///
  /// Returns a list of maps, each representing a zone with its details.
  Future<List<Map<String, dynamic>>> getAllZones() async {
    final db = await _db.database;
    return await db.query('world_zones');
  }

  /// Unlocks zones for the user if they have reached the required level.
  ///
  /// [userLevel] - The current level of the user.
  ///
  /// Checks all zones and unlocks the ones where the user's level is
  /// greater than or equal to the zone's minimum level requirement.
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

import 'package:focus_leveling/data/local/database/database_helper.dart';

class BossRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<Map<String, dynamic>?> getBoss(String id) async {
    final db = await _db.database;
    final result = await db.query('bosses', where: 'id = ?', whereArgs: [id]);
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> damageBoss(String id, int damage) async {
    final db = await _db.database;
    final boss = await getBoss(id);
    if (boss == null) return;

    final newHealth = (boss['health'] as int) - damage;
    if (newHealth <= 0) {
      await db.update('bosses', {
        'health': 0,
        'defeated': 1,
        'defeated_at': DateTime.now().millisecondsSinceEpoch,
      }, where: 'id = ?', whereArgs: [id]);
    } else {
      await db.update('bosses', {'health': newHealth}, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<bool> isDefeated(String id) async {
    final boss = await getBoss(id);
    return boss?['defeated'] == 1;
  }
}
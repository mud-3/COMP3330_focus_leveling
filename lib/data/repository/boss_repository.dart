/// Boss Repository
///
/// Manages boss entities and their associated milestones.
/// Bosses represent major projects or goals with multiple sub-tasks.
///
/// **Key Features**:
/// - Boss CRUD operations with cascade handling for milestones
/// - Milestone management and completion tracking
/// - Boss defeat/completion tracking
/// - Automatic milestone ordering
import '../database/database_helper.dart';
import '../models/boss.dart';

class BossRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Retrieves all bosses from the database, including their associated milestones.
  Future<List<Boss>> getAllBosses() async {
    final db = await _dbHelper.database;
    final bossMaps = await db.query('bosses');

    List<Boss> bosses = [];
    for (var map in bossMaps) {
      final bossId = map['id'] as String;
      final milestoneMaps = await db.query(
        'milestones',
        where: 'boss_id = ?',
        whereArgs: [bossId],
        orderBy: 'order_index ASC',
      );
      final milestones = milestoneMaps
          .map((m) => Milestone.fromMap(m))
          .toList();
      bosses.add(Boss.fromMap(map, milestones: milestones));
    }
    return bosses;
  }

  /// Retrieves a boss by its ID, including the associated milestones.
  Future<Boss?> getBossById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query('bosses', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      final milestoneMaps = await db.query(
        'milestones',
        where: 'boss_id = ?',
        whereArgs: [id],
        orderBy: 'order_index ASC',
      );
      final milestones = milestoneMaps
          .map((m) => Milestone.fromMap(m))
          .toList();
      return Boss.fromMap(maps.first, milestones: milestones);
    }
    return null;
  }

  /// Adds a new boss and its associated milestones to the database.
  Future<void> addBoss(Boss boss) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.insert('bosses', boss.toMap());
      for (var milestone in boss.milestones) {
        await txn.insert('milestones', milestone.toMap());
      }
    });
  }

  /// Updates an existing boss in the database.
  Future<void> updateBoss(Boss boss) async {
    final db = await _dbHelper.database;
    await db.update(
      'bosses',
      boss.toMap(),
      where: 'id = ?',
      whereArgs: [boss.id],
    );
    // Note: Milestones are usually updated separately or via specific methods
  }

  /// Deletes a boss and its associated milestones from the database.
  Future<void> deleteBoss(String id) async {
    final db = await _dbHelper.database;
    await db.delete('bosses', where: 'id = ?', whereArgs: [id]);
    // Cascade delete handles milestones
  }

  /// Updates an existing milestone in the database.
  Future<void> updateMilestone(Milestone milestone) async {
    final db = await _dbHelper.database;
    await db.update(
      'milestones',
      milestone.toMap(),
      where: 'id = ?',
      whereArgs: [milestone.id],
    );
  }

  /// Marks a milestone as completed or not completed.
  Future<void> completeMilestone(String milestoneId, bool isCompleted) async {
    final db = await _dbHelper.database;
    await db.update(
      'milestones',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [milestoneId],
    );
  }

  /// Marks a boss as defeated, updating its health and defeat timestamp.
  Future<void> defeatBoss(String bossId) async {
    final db = await _dbHelper.database;
    await db.update(
      'bosses',
      {
        'defeated': 1,
        'defeated_at': DateTime.now().millisecondsSinceEpoch,
        'health': 0,
      },
      where: 'id = ?',
      whereArgs: [bossId],
    );
  }
}

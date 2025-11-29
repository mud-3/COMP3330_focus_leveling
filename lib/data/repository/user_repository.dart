/// User Repository
///
/// Handles all database operations related to the user profile.
/// Manages user data persistence, check-in tracking, and profile updates.
///
/// **Key Operations**:
/// - Get and update user profile
/// - Track daily check-ins
/// - Manage user statistics (XP, level, health, streak)

import 'package:focus_leveling/data/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_profile.dart';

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

  // Daily check-in: returns (success, updated user)
  // Keeping this here for now as it involves DB transaction logic specific to check-in
  // But the XP calculation should ideally be passed in or handled by service
  Future<bool> hasCheckedInToday() async {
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

    return res.isNotEmpty && res.first['value'] == todayKey;
  }

  Future<void> markCheckInToday() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final todayKey = now.toIso8601String().substring(0, 10);

    final value = <String, Object?>{'key': 'last_check_in', 'value': todayKey};
    await db.insert(
      'app_meta',
      value,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

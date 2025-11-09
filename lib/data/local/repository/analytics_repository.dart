import 'package:focus_leveling/data/local/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class AnalyticsRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Weekly study hours per subject
  Future<Map<String, double>> getWeeklyHoursBySubject() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();
    final weekAgo = now.subtract(Duration(days: 7)).millisecondsSinceEpoch;

    final result = await db.rawQuery('''
      SELECT subject, SUM(duration) as total_minutes
      FROM sessions
      WHERE start_time >= ?
      GROUP BY subject
    ''', [weekAgo]);

    final Map<String, double> hours = {};
    for (var row in result) {
      final subject = row['subject'] as String? ?? 'Unknown';
      final minutes = (row['total_minutes'] as int?) ?? 0;
      hours[subject] = minutes / 60.0;
    }
    return hours;
  }

  // Task completion rate (last 7 days)
  Future<double> getCompletionRate() async {
    final db = await _dbHelper.database;
    final weekAgo = DateTime.now().subtract(Duration(days: 7)).millisecondsSinceEpoch;

    final total = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM todos WHERE deadline >= ?', [weekAgo])) ??
        0;

    final completed = Sqflite.firstIntValue(await db.rawQuery(
        'SELECT COUNT(*) FROM todos WHERE completed = 1 AND deadline >= ?', [weekAgo])) ??
        0;

    return total > 0 ? (completed / total) * 100 : 0.0;
  }

  // Total study time today
  Future<double> getTodayHours() async {
    final db = await _dbHelper.database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day).millisecondsSinceEpoch;

    final result = await db.rawQuery('''
      SELECT SUM(duration) as total_minutes
      FROM sessions
      WHERE start_time >= ?
    ''', [startOfDay]);

    final minutes = (result.first['total_minutes'] as int?) ?? 0;
    return minutes / 60.0;
  }
}
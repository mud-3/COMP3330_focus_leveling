/// Analytics Repository
///
/// Provides aggregated data and statistics for the analytics screen.
/// Performs complex database queries to generate productivity insights.
///
/// **Key Responsibilities**:
/// - Calculate weekly hours by category
/// - Compute task completion rates
/// - Generate streak heatmaps
/// - Aggregate daily statistics
///
/// **Analytics Metrics**:
/// - **Weekly Hours by Category**: Sum of session durations per category (last 7 days)
/// - **Completion Rate**: Percentage of tasks completed on time
/// - **Streak Heatmap**: Daily activity data for the last 30 days
/// - **Today's Hours**: Total study time for current day
///
/// **Data Sources**:
/// - Sessions table: Duration and timing data
/// - Tasks table: Completion status
/// - Categories table: Category grouping
///
/// **Usage**:
/// ```dart
/// final repo = AnalyticsRepository();
/// final weeklyHours = await repo.getWeeklyHoursByCategory();
/// // Returns: {'Study': 15.5, 'Work': 20.3, 'Exercise': 5.0}
/// ```
///
/// **Performance**:
/// - Uses SQL aggregations for efficiency
/// - Queries are optimized with date range filters
/// - Results cached in AnalyticsViewModel
import 'package:focus_leveling/data/database/database_helper.dart';
import 'package:sqflite/sqflite.dart';

class AnalyticsRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // 7-day hours per category
  Future<Map<String, double>> getWeeklyHoursByCategory() async {
    final db = await _db.database;
    final weekAgo = DateTime.now()
        .subtract(Duration(days: 7))
        .millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
      SELECT c.name as category_name, SUM(s.duration) as total_minutes
      FROM sessions s
      JOIN categories c ON s.category_id = c.id
      WHERE s.start_time >= ?
      GROUP BY c.name
    ''',
      [weekAgo],
    );

    final Map<String, double> hours = {};
    for (var row in result) {
      final category = row['category_name'] as String? ?? 'Unknown';
      final minutes = (row['total_minutes'] as int?) ?? 0;
      hours[category] = minutes / 60.0;
    }
    return hours;
  }

  // Task completion rate (last 7 days)
  Future<double> getCompletionRate() async {
    final db = await _db.database;
    final weekAgo = DateTime.now()
        .subtract(Duration(days: 7))
        .millisecondsSinceEpoch;

    final total =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM todos WHERE deadline >= ?', [
            weekAgo,
          ]),
        ) ??
        0;

    final completed =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM todos WHERE completed = 1 AND deadline >= ?',
            [weekAgo],
          ),
        ) ??
        0;

    return total > 0 ? (completed / total) * 100 : 0.0;
  }

  // Streak heatmap: last 30 days
  Future<List<Map<String, dynamic>>> getStreakHeatmap() async {
    final db = await _db.database;
    final now = DateTime.now();
    final List<Map<String, dynamic>> heatmap = [];

    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final start = DateTime(
        date.year,
        date.month,
        date.day,
      ).millisecondsSinceEpoch;
      final end = start + 86400000 - 1;

      final result = await db.rawQuery(
        '''
        SELECT COUNT(*) as sessions
        FROM sessions
        WHERE start_time >= ? AND start_time <= ?
      ''',
        [start, end],
      );

      final sessions = (result.first['sessions'] as int?) ?? 0;
      heatmap.add({
        'date': date,
        'value': sessions > 0 ? 1 : 0, // 1 = studied
      });
    }
    return heatmap;
  }

  // Today's study hours
  Future<double> getTodayHours() async {
    final db = await _db.database;
    final today = DateTime.now();
    final startOfDay = DateTime(
      today.year,
      today.month,
      today.day,
    ).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
      SELECT SUM(duration) as total_minutes
      FROM sessions
      WHERE start_time >= ?
    ''',
      [startOfDay],
    );

    final minutes = (result.first['total_minutes'] as int?) ?? 0;
    return minutes / 60.0;
  }
}

/// Session Repository
///
/// Manages study/work session data and calculations.
/// Handles both live-tracked sessions and manually recorded past sessions.
///
/// **Key Features**:
/// - Start and end session tracking
/// - Automatic XP calculation based on duration and difficulty
/// - Session history queries by date/date range
/// - Manual session recording for retroactive logging
/// - Development utilities for testing
///
/// **XP Calculation**: 1 XP per 10 minutes per difficulty level
/// (e.g., 60-minute session at difficulty 2 = 12 XP)

import 'package:focus_leveling/data/database/database_helper.dart';
import '../models/study_session.dart';

class SessionRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Start a study session
  Future<StudySession> startSession({
    required int todoId,
    required int categoryId,
  }) async {
    final session = StudySession(
      todoId: todoId,
      categoryId: categoryId,
      startTime: DateTime.now(),
    );

    final id = await _db.addSession(session.toMap());
    return session.copyWith(id: id);
  }

  // End session + calculate XP & duration
  Future<StudySession> endSession({
    required int sessionId,
    required int difficulty,
  }) async {
    final db = await _db.database;
    final result = await db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
    );
    if (result.isEmpty) throw Exception("Session not found");

    final map = result.first;
    final startTime = DateTime.fromMillisecondsSinceEpoch(
      map['start_time'] as int,
    );
    final endTime = DateTime.now();
    final duration = endTime.difference(startTime).inMinutes;

    final xpEarned =
        difficulty * duration ~/ 10; // 1 XP per 10 min per difficulty

    await db.update(
      'sessions',
      {
        'end_time': endTime.millisecondsSinceEpoch,
        'duration': duration,
        'xp_earned': xpEarned,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    );

    return StudySession.fromMap({
      ...map,
      'end_time': endTime.millisecondsSinceEpoch,
      'duration': duration,
      'xp_earned': xpEarned,
    });
  }

  Future<List<StudySession>> getTodaySessions() async {
    final db = await _db.database;
    final today = DateTime.now();
    final startOfDay = DateTime(
      today.year,
      today.month,
      today.day,
    ).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
      SELECT s.*, s.session_name, c.name as category_name, c.color as category_color, t.title as todo_title
      FROM sessions s
      LEFT JOIN categories c ON s.category_id = c.id
      LEFT JOIN todos t ON s.todo_id = t.id
      WHERE s.start_time >= ?
    ''',
      [startOfDay],
    );

    return result.map((m) => StudySession.fromMap(m)).toList();
  }

  // Get sessions for a specific date
  Future<List<StudySession>> getSessionsByDate(DateTime date) async {
    final db = await _db.database;
    final startOfDay = DateTime(
      date.year,
      date.month,
      date.day,
    ).millisecondsSinceEpoch;
    final endOfDay = DateTime(
      date.year,
      date.month,
      date.day,
      23,
      59,
      59,
    ).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
      SELECT s.*, s.session_name, c.name as category_name, c.color as category_color, t.title as todo_title
      FROM sessions s
      LEFT JOIN categories c ON s.category_id = c.id
      LEFT JOIN todos t ON s.todo_id = t.id
      WHERE s.start_time >= ? AND s.start_time <= ?
      ORDER BY s.start_time ASC
    ''',
      [startOfDay, endOfDay],
    );

    return result.map((m) => StudySession.fromMap(m)).toList();
  }

  // Get sessions for a date range
  Future<List<StudySession>> getSessionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _db.database;
    final start = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    ).millisecondsSinceEpoch;
    final end = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
      23,
      59,
      59,
    ).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      '''
      SELECT s.*, s.session_name, c.name as category_name, c.color as category_color, t.title as todo_title
      FROM sessions s
      LEFT JOIN categories c ON s.category_id = c.id
      LEFT JOIN todos t ON s.todo_id = t.id
      WHERE s.start_time >= ? AND s.start_time <= ?
      ORDER BY s.start_time ASC
    ''',
      [start, end],
    );

    return result.map((m) => StudySession.fromMap(m)).toList();
  }

  // Get total XP earned on a specific date
  Future<int> getXpByDate(DateTime date) async {
    final db = await _db.database;
    final startOfDay = DateTime(
      date.year,
      date.month,
      date.day,
    ).millisecondsSinceEpoch;
    final endOfDay = DateTime(
      date.year,
      date.month,
      date.day,
      23,
      59,
      59,
    ).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      'SELECT SUM(xp_earned) as total FROM sessions WHERE start_time >= ? AND start_time <= ? AND xp_earned IS NOT NULL',
      [startOfDay, endOfDay],
    );

    return (result.first['total'] as int?) ?? 0;
  }

  // Get XP by date for multiple dates (for monthly view)
  Future<Map<String, int>> getXpByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final sessions = await getSessionsByDateRange(startDate, endDate);
    final Map<String, int> xpByDate = {};

    for (final session in sessions) {
      final xp = session.xpEarned;
      if (xp > 0) {
        final dateKey = _getDateKey(session.startTime);
        xpByDate[dateKey] = (xpByDate[dateKey] ?? 0) + xp;
      }
    }

    return xpByDate;
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Clear all sessions (for testing)
  Future<void> clearAllSessions() async {
    final db = await _db.database;
    await db.delete('sessions');
    print('🗑️ Cleared all sessions');
  }

  /// Record a manual (past) session that was not tracked live in the app.
  /// This inserts a session row with explicit start/end time and duration.
  /// XP is not calculated here; use [UserRepository.completeTaskFromSession]
  /// to finalize XP and user stats based on this session.
  Future<StudySession> recordManualSession({
    required int categoryId,
    required String sessionName,
    required int difficulty,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final db = await _db.database;
    final durationMinutes = endTime.difference(startTime).inMinutes;
    if (durationMinutes <= 0) {
      throw ArgumentError('End time must be after start time');
    }

    // Calculate XP: 1 XP per 10 min per difficulty
    final xpEarned = difficulty * durationMinutes ~/ 10;

    final sessionId = await db.insert('sessions', {
      'todo_id': null,
      'category_id': categoryId,
      'session_name': sessionName,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime.millisecondsSinceEpoch,
      'duration': durationMinutes,
      'xp_earned': xpEarned,
    });

    return StudySession(
      id: sessionId,
      categoryId: categoryId,
      sessionName: sessionName,
      startTime: startTime,
      endTime: endTime,
      duration: durationMinutes,
      xpEarned: xpEarned,
    );
  }

  /// DEV ONLY: Shift a session's start_time backward by [delta] in the DB.
  /// This effectively increases its duration for XP and calendar calculations.
  Future<void> devShiftSessionStart({
    required int sessionId,
    required Duration delta,
  }) async {
    final db = await _db.database;
    final result = await db.query(
      'sessions',
      where: 'id = ?',
      whereArgs: [sessionId],
      limit: 1,
    );
    if (result.isEmpty) return;
    final map = result.first;
    final startMillis = map['start_time'] as int?;
    if (startMillis == null) return;
    final startTime = DateTime.fromMillisecondsSinceEpoch(startMillis);
    final shifted = startTime.subtract(delta);

    await db.update(
      'sessions',
      {'start_time': shifted.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [sessionId],
    );
  }
}

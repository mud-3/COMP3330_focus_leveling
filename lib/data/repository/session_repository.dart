import 'package:focus_leveling/data/database/database_helper.dart';
import '../models/study_session.dart';

class SessionRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // Start a study session
  Future<StudySession> startSession({
    required int todoId,
    required String subject,
  }) async {
    final session = StudySession(
      todoId: todoId,
      subject: subject,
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
    final result = await db.query('sessions', where: 'id = ?', whereArgs: [sessionId]);
    if (result.isEmpty) throw Exception("Session not found");

    final map = result.first;
    final startTime = DateTime.fromMillisecondsSinceEpoch(map['start_time'] as int);
    final endTime = DateTime.now();
    final duration = endTime.difference(startTime).inMinutes;

    final xpEarned = difficulty * duration ~/ 10; // 1 XP per 10 min per difficulty

    await db.update('sessions', {
      'end_time': endTime.millisecondsSinceEpoch,
      'duration': duration,
      'xp_earned': xpEarned,
    }, where: 'id = ?', whereArgs: [sessionId]);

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
    final startOfDay = DateTime(today.year, today.month, today.day).millisecondsSinceEpoch;

    final result = await db.query(
      'sessions',
      where: 'start_time >= ?',
      whereArgs: [startOfDay],
    );

    return result.map((m) => StudySession.fromMap(m)).toList();
  }

  // Get sessions for a specific date
  Future<List<StudySession>> getSessionsByDate(DateTime date) async {
    final db = await _db.database;
    final startOfDay = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59).millisecondsSinceEpoch;

    final result = await db.query(
      'sessions',
      where: 'start_time >= ? AND start_time <= ?',
      whereArgs: [startOfDay, endOfDay],
      orderBy: 'start_time ASC',
    );

    return result.map((m) => StudySession.fromMap(m)).toList();
  }

  // Get sessions for a date range
  Future<List<StudySession>> getSessionsByDateRange(DateTime startDate, DateTime endDate) async {
    final db = await _db.database;
    final start = DateTime(startDate.year, startDate.month, startDate.day).millisecondsSinceEpoch;
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59).millisecondsSinceEpoch;

    final result = await db.query(
      'sessions',
      where: 'start_time >= ? AND start_time <= ?',
      whereArgs: [start, end],
      orderBy: 'start_time ASC',
    );

    return result.map((m) => StudySession.fromMap(m)).toList();
  }

  // Get total XP earned on a specific date
  Future<int> getXpByDate(DateTime date) async {
    final db = await _db.database;
    final startOfDay = DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59).millisecondsSinceEpoch;

    final result = await db.rawQuery(
      'SELECT SUM(xp_earned) as total FROM sessions WHERE start_time >= ? AND start_time <= ? AND xp_earned IS NOT NULL',
      [startOfDay, endOfDay],
    );

    return (result.first['total'] as int?) ?? 0;
  }

  // Get XP by date for multiple dates (for monthly view)
  Future<Map<String, int>> getXpByDateRange(DateTime startDate, DateTime endDate) async {
    final sessions = await getSessionsByDateRange(startDate, endDate);
    final Map<String, int> xpByDate = {};

    for (final session in sessions) {
      final xp = session.xpEarned;
      if (xp != null && xp > 0) {
        final dateKey = _getDateKey(session.startTime);
        xpByDate[dateKey] = (xpByDate[dateKey] ?? 0) + xp;
      }
    }

    return xpByDate;
  }

  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // FOR TESTING: Add fake sessions with various durations and XP
  Future<void> addFakeTestSessions() async {
    final db = await _db.database;
    final now = DateTime.now();

    // Generate fake sessions for the past 2 weeks
    final fakeSessions = [
      // Today - multiple sessions
      {
        'todo_id': 1,
        'subject': 'Math Study',
        'start_time': DateTime(now.year, now.month, now.day, 9, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day, 10, 30).millisecondsSinceEpoch,
        'duration': 90,
        'xp_earned': 135,
      },
      {
        'todo_id': 2,
        'subject': 'Programming',
        'start_time': DateTime(now.year, now.month, now.day, 14, 15).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day, 16, 45).millisecondsSinceEpoch,
        'duration': 150,
        'xp_earned': 225,
      },
      {
        'todo_id': 3,
        'subject': 'Reading',
        'start_time': DateTime(now.year, now.month, now.day, 19, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day, 20, 0).millisecondsSinceEpoch,
        'duration': 60,
        'xp_earned': 90,
      },

      // Yesterday
      {
        'todo_id': 4,
        'subject': 'Physics Lab',
        'start_time': DateTime(now.year, now.month, now.day - 1, 10, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 1, 12, 30).millisecondsSinceEpoch,
        'duration': 150,
        'xp_earned': 300,
      },
      {
        'todo_id': 5,
        'subject': 'Essay Writing',
        'start_time': DateTime(now.year, now.month, now.day - 1, 15, 30).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 1, 17, 0).millisecondsSinceEpoch,
        'duration': 90,
        'xp_earned': 180,
      },

      // 2 days ago
      {
        'todo_id': 6,
        'subject': 'Chemistry',
        'start_time': DateTime(now.year, now.month, now.day - 2, 8, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 2, 9, 45).millisecondsSinceEpoch,
        'duration': 105,
        'xp_earned': 157,
      },

      // 3 days ago - longer session
      {
        'todo_id': 7,
        'subject': 'Project Work',
        'start_time': DateTime(now.year, now.month, now.day - 3, 13, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 3, 17, 30).millisecondsSinceEpoch,
        'duration': 270,
        'xp_earned': 405,
      },

      // 4 days ago
      {
        'todo_id': 8,
        'subject': 'Language Practice',
        'start_time': DateTime(now.year, now.month, now.day - 4, 11, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 4, 12, 15).millisecondsSinceEpoch,
        'duration': 75,
        'xp_earned': 112,
      },

      // 5 days ago - very long session
      {
        'todo_id': 9,
        'subject': 'Marathon Study',
        'start_time': DateTime(now.year, now.month, now.day - 5, 9, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 5, 13, 30).millisecondsSinceEpoch,
        'duration': 270,
        'xp_earned': 540,
      },

      // 6 days ago
      {
        'todo_id': 10,
        'subject': 'History Review',
        'start_time': DateTime(now.year, now.month, now.day - 6, 16, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 6, 17, 30).millisecondsSinceEpoch,
        'duration': 90,
        'xp_earned': 135,
      },

      // 1 week ago - multiple sessions
      {
        'todo_id': 11,
        'subject': 'Music Practice',
        'start_time': DateTime(now.year, now.month, now.day - 7, 10, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 7, 11, 0).millisecondsSinceEpoch,
        'duration': 60,
        'xp_earned': 90,
      },
      {
        'todo_id': 12,
        'subject': 'Art Project',
        'start_time': DateTime(now.year, now.month, now.day - 7, 14, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 7, 16, 30).millisecondsSinceEpoch,
        'duration': 150,
        'xp_earned': 225,
      },

      // Various days in the past month with different XP levels
      {
        'todo_id': 13,
        'subject': 'Coding Challenge',
        'start_time': DateTime(now.year, now.month, now.day - 10, 13, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 10, 15, 0).millisecondsSinceEpoch,
        'duration': 120,
        'xp_earned': 240,
      },
      {
        'todo_id': 14,
        'subject': 'Research',
        'start_time': DateTime(now.year, now.month, now.day - 12, 10, 30).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 12, 12, 0).millisecondsSinceEpoch,
        'duration': 90,
        'xp_earned': 180,
      },
      {
        'todo_id': 15,
        'subject': 'Workout',
        'start_time': DateTime(now.year, now.month, now.day - 14, 7, 0).millisecondsSinceEpoch,
        'end_time': DateTime(now.year, now.month, now.day - 14, 8, 0).millisecondsSinceEpoch,
        'duration': 60,
        'xp_earned': 60,
      },
    ];

    // Insert all fake sessions
    for (final session in fakeSessions) {
      await db.insert('sessions', session);
    }

    print('✅ Added ${fakeSessions.length} fake test sessions');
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
  Future<int> recordManualSession({
    required String subject,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final db = await _db.database;
    final durationMinutes = endTime.difference(startTime).inMinutes;
    if (durationMinutes <= 0) {
      throw ArgumentError('End time must be after start time');
    }

    final sessionId = await db.insert('sessions', {
      'todo_id': null,
      'subject': subject,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime.millisecondsSinceEpoch,
      'duration': durationMinutes,
      'xp_earned': null,
    });

    return sessionId;
  }

  /// DEV ONLY: Shift a session's start_time backward by [delta] in the DB.
  /// This effectively increases its duration for XP and calendar calculations.
  Future<void> devShiftSessionStart({
    required int sessionId,
    required Duration delta,
  }) async {
    final db = await _db.database;
    final result = await db.query('sessions', where: 'id = ?', whereArgs: [sessionId], limit: 1);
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
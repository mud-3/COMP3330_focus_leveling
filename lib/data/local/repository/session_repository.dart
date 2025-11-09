import 'package:focus_leveling/data/local/database/database_helper.dart';
import '../model/study_session.dart';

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
}
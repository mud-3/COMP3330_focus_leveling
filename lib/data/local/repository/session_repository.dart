import 'package:focus_leveling/data/local/database/database_helper.dart';
import '../model/study_session.dart';

class SessionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<int> startSession(StudySession session) async {
    return await _dbHelper.addSession(session.toMap());
  }

  Future<void> endSession(int sessionId, DateTime endTime, int xpEarned) async {
    final duration = endTime.difference(DateTime.now()).inMinutes.abs();
    await _dbHelper.database.then((db) => db.update(
      'sessions',
      {
        'end_time': endTime.millisecondsSinceEpoch,
        'duration': duration,
        'xp_earned': xpEarned,
      },
      where: 'id = ?',
      whereArgs: [sessionId],
    ));
  }

  Future<List<StudySession>> getAllSessions() async {
    final maps = await _dbHelper.getSessions();
    return maps.map((m) => StudySession.fromMap(m)).toList();
  }
}
import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/study_session.dart';
import 'package:focus_leveling/data/repository/session_repository.dart';

enum SessionState { idle, running, paused }

class SessionViewModel extends ChangeNotifier {
  final SessionRepository _sessionRepository = SessionRepository();

  // Current session tracking
  StudySession? _currentSession;
  SessionState _sessionState = SessionState.idle;
  DateTime? _startTime;
  DateTime? _pauseTime;
  Duration _elapsedTime = Duration.zero;
  Duration _pausedDuration = Duration.zero;

  // Getters
  StudySession? get currentSession => _currentSession;
  SessionState get sessionState => _sessionState;
  Duration get elapsedTime => _elapsedTime;
  bool get isRunning => _sessionState == SessionState.running;
  bool get isPaused => _sessionState == SessionState.paused;

  // Start a new study session
  Future<void> startSession({
    required int todoId,
    required String subject,
  }) async {
    _currentSession = await _sessionRepository.startSession(
      todoId: todoId,
      subject: subject,
    );
    _startTime = DateTime.now();
    _sessionState = SessionState.running;
    _elapsedTime = Duration.zero;
    _pausedDuration = Duration.zero;
    notifyListeners();
  }

  // Update elapsed time (call this periodically from UI)
  void updateElapsedTime() {
    if (_sessionState == SessionState.running && _startTime != null) {
      final now = DateTime.now();
      _elapsedTime = now.difference(_startTime!) - _pausedDuration;
      notifyListeners();
    }
  }

  // Pause the session
  void pauseSession() {
    if (_sessionState == SessionState.running) {
      _pauseTime = DateTime.now();
      _sessionState = SessionState.paused;
      notifyListeners();
    }
  }

  // Resume the session
  void resumeSession() {
    if (_sessionState == SessionState.paused && _pauseTime != null) {
      _pausedDuration += DateTime.now().difference(_pauseTime!);
      _pauseTime = null;
      _sessionState = SessionState.running;
      notifyListeners();
    }
  }

  // Stop and save the session
  Future<StudySession> stopSession(int difficulty) async {
    if (_currentSession == null) {
      throw Exception("No active session to stop");
    }

    final completedSession = await _sessionRepository.endSession(
      sessionId: _currentSession!.id!,
      difficulty: difficulty,
    );

    _sessionState = SessionState.idle;
    _currentSession = null;
    _startTime = null;
    _pauseTime = null;
    _elapsedTime = Duration.zero;
    _pausedDuration = Duration.zero;
    notifyListeners();

    return completedSession;
  }

  // Get today's sessions
  Future<List<StudySession>> getTodaySessions() async {
    return await _sessionRepository.getTodaySessions();
  }

  // Reset session state
  void resetSession() {
    _sessionState = SessionState.idle;
    _currentSession = null;
    _startTime = null;
    _pauseTime = null;
    _elapsedTime = Duration.zero;
    _pausedDuration = Duration.zero;
    notifyListeners();
  }
}

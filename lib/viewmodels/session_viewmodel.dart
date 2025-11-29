/// Session ViewModel
///
/// Manages study/work session state and timer functionality.
/// Handles session lifecycle: start, pause, resume, and stop.
///
/// **Key Responsibilities**:
/// - Session timer management
/// - Session state tracking (idle/running/paused)
/// - Elapsed time calculation
/// - Session persistence via repository
///
/// **Session States**:
/// - `idle`: No active session
/// - `running`: Session in progress
/// - `paused`: Session temporarily stopped
///
/// **Usage**:
/// 1. Call `startSession()` to begin tracking
/// 2. Call `updateElapsedTime()` periodically (e.g., every second)
/// 3. Use `pauseSession()` / `resumeSession()` for breaks
/// 4. Call `stopSession()` to end and persist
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
    required int categoryId,
  }) async {
    _currentSession = await _sessionRepository.startSession(
      todoId: todoId,
      categoryId: categoryId,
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

  Future<List<StudySession>> getSessionsByDate(DateTime date) {
    return _sessionRepository.getSessionsByDate(date);
  }

  Future<Map<String, int>> getXpByDateRange(DateTime start, DateTime end) {
    return _sessionRepository.getXpByDateRange(start, end);
  }

  /// Record a manual (past) session that was not tracked live in the app.
  /// Returns the created session.
  Future<StudySession> recordManualSession({
    required int categoryId,
    required String sessionName,
    required int difficulty,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final session = await _sessionRepository.recordManualSession(
      categoryId: categoryId,
      sessionName: sessionName,
      difficulty: difficulty,
      startTime: startTime,
      endTime: endTime,
    );
    notifyListeners();
    return session;
  }

  /// DEV ONLY: Shift the current running session's start time backwards in the DB
  /// and in-memory so duration/XP/calendar reflect the added time.
  Future<void> devAddTimeToCurrentSession(Duration delta) async {
    if (_currentSession == null) return;
    // Update DB start_time
    await _sessionRepository.devShiftSessionStart(
      sessionId: _currentSession!.id!,
      delta: delta,
    );
    // Update in-memory startTime for the stopwatch
    if (_sessionState == SessionState.running && _startTime != null) {
      _startTime = _startTime!.subtract(delta);
      updateElapsedTime();
    }
  }
}

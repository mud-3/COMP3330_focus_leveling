import 'package:flutter/material.dart';
import 'package:focus_leveling/data/models/user_profile.dart';
import 'package:focus_leveling/data/repository/user_repository.dart';
import 'package:focus_leveling/data/models/study_session.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _userRepository = UserRepository();
  UserProfile? _user;

  UserProfile? get user => _user;
  int get xp => _user?.xp ?? 0;
  int get level => _user?.level ?? 1;
  int get maxXp => _user != null ? _getMaxXp(_user!.level) : 1000;

  UserViewModel() {
    loadUser();
  }

  Future<void> loadUser() async {
    _user = await _userRepository.getUser();
    notifyListeners();
  }

  Future<void> addXP(int difficulty, int minutes) async {
    _user = await _userRepository.addXP(difficulty, minutes);
    notifyListeners();
  }

  Future<bool> dailyCheckIn({int xpReward = 50}) async {
    final (success, updatedUser) = await _userRepository.dailyCheckIn(xpReward: xpReward);
    _user = updatedUser;
    notifyListeners();
    return success;
  }

  /// Apply XP/health/totalHours from a completed session stored in the DB.
  Future<void> completeTaskFromSession({
    required int sessionId,
    required int difficulty,
    required bool onTime,
    StudySession? endedSession,
  }) async {
    _user = await _userRepository.completeTaskFromSession(
      sessionId: sessionId,
      difficulty: difficulty,
      onTime: onTime,
      endedSession: endedSession,
    );
    notifyListeners();
  }

  int _getMaxXp(int level) {
    // Example: XP needed increases per level
    return 1000 + (level - 1) * 200;
  }
}

import 'package:flutter/material.dart';
import 'package:focus_leveling/models/model/user_profile.dart';
import 'package:focus_leveling/models/repository/user_repository.dart';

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

  int _getMaxXp(int level) {
    // Example: XP needed increases per level
    return 1000 + (level - 1) * 200;
  }
}


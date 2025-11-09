import 'package:focus_leveling/data/local/database/database_helper.dart';
import '../model/user_profile.dart';

class UserRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<UserProfile> getUser() async {
    final map = await _dbHelper.getUserProfile();
    if (map == null) {
      // Create default user
      final defaultUser = UserProfile(
        id: 1,
        name: 'Student',
        level: 1,
        xp: 0,
        health: 100,
        streak: 0,
        totalHours: 0.0,
        lastLoginDate: DateTime.now(),
      );
      await _dbHelper.updateUserProfile(defaultUser.toMap());
      return defaultUser;
    }
    return UserProfile.fromMap(map);
  }

  Future<void> updateUser(UserProfile user) async {
    await _dbHelper.updateUserProfile(user.toMap());
  }

  Future<UserProfile> addXP(int difficulty, int minutes) async {
    var user = await getUser();
    final xpGain = calculateXP(difficulty, minutes);
    final newXp = user.xp + xpGain;
    final newLevel = getLevelFromXP(newXp);

    user = user.copyWith(
      xp: newXp,
      level: newLevel,
    );

    await updateUser(user);
    return user;
  }
  // XP Calculation
  int calculateXP(int difficulty, int minutes) {
    return difficulty * minutes ~/ 10; // e.g., Hard (3) x 60min = 18 XP
  }

  int getLevelFromXP(int xp) {
    return 1 + (xp ~/ 100); // Level 2 at 100 XP
  }
}
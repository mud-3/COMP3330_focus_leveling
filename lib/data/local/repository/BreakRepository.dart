import 'package:focus_leveling/data/local/database/database_helper.dart';
import 'package:focus_leveling/data/local/repository/user_repository.dart';

class BreakRepository {
  final UserRepository _userRepo = UserRepository();

  // Check if break is needed
  Future<bool> isBreakNeeded() async {
    final user = await _userRepo.getUser();
    return user.health < 30;
  }

  // Start break → restore health over time
  Future<void> startBreak() async {
    var user = await _userRepo.getUser();
    if (user.health >= 100) return;

    // Restore 20 health per minute (simulated)
    final restoreAmount = 20;
    final newHealth = (user.health + restoreAmount).clamp(0, 100);

    user = user.copyWith(health: newHealth);
    await UserRepository().updateUser(user);

    print("Break started! Health restored to ${user.health}%");
  }

  // Force break alert (call from UI)
  Future<void> triggerBreakAlert() async {
    if (await isBreakNeeded()) {
      print("TAKE A BREAK! Your health is low.");
      await startBreak();
    }
  }
}
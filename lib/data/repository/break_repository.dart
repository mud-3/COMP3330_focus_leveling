/// Break Repository
///
/// Manages user break/rest mechanics and health restoration.
/// Monitors health levels and triggers break alerts when health is low.
///
/// **Key Responsibilities**:
/// - Check if user needs a break (health < 30)
/// - Restore health during breaks
/// - Trigger break alerts
///
/// **Health Restoration**:
/// - Restores 20 HP per break session
/// - Maximum health: 100
/// - Auto-triggers when health drops below 30
///
/// **Usage**:
/// ```dart
/// final repo = BreakRepository();
/// if (await repo.isBreakNeeded()) {
///   await repo.startBreak(); // Restores 20 HP
/// }
/// ```
///
/// **Note**: This repository works in conjunction with UserViewModel's
/// health regeneration system for continuous background recovery.
import 'package:focus_leveling/data/repository/user_repository.dart';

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

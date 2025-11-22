class GamificationService {
  // XP Calculation
  int calculateXP(int difficulty, int minutes) {
    return difficulty * minutes ~/ 10; // e.g., Hard (3) x 60min = 18 XP
  }

  int getLevelFromXP(int xp) {
    return 1 + (xp ~/ 100); // Level 2 at 100 XP
  }

  // Health Calculation
  int calculateHealthAfterPenalty(int currentHealth, bool onTime) {
    final penalty = onTime ? 0 : 10;
    return (currentHealth - penalty).clamp(0, 100);
  }

  int calculateHealthAfterConsumption(int currentHealth, int amount) {
    return (currentHealth - amount).clamp(0, 100);
  }

  int calculateHealthAfterRestore(int currentHealth, int amount) {
    return (currentHealth + amount).clamp(0, 100);
  }
}

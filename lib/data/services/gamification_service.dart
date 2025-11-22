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

  int calculateHealthDecrease(int currentHealth, int difficulty) {
    int penalty;
    if (difficulty == 1) {
      penalty = 1; // Easy
    } else if (difficulty == 2) {
      penalty = 2; // Normal
    } else {
      penalty = 3; // Hard (3)
    }
    return (currentHealth - penalty).clamp(0, 100);
  }

  int calculateHealthRegen(int currentHealth) {
    return (currentHealth + 5).clamp(0, 100);
  }

  // Get badge name based on Category XP
  String getCategoryBadge(int xp) {
    if (xp >= 500) return 'Legendary Hero';
    if (xp >= 400) return 'Pro';
    if (xp >= 300) return 'Epic Warrior';
    if (xp >= 200) return 'Veteran';
    if (xp >= 100) return 'Experienced Traveller';
    if (xp >= 50) return 'Junior';
    return 'Rookie';
  }
}

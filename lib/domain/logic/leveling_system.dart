class LevelingSystem {
  static int calculateTaskXp(int difficulty, int minutes) {
    return difficulty * minutes ~/ 10; // e.g., Hard (3) x 60min = 18 XP
  }

  static int getMaxXp(int level) {
    // Example: XP needed increases per level
    return 1000 + (level - 1) * 200;
  }

  /// Calculates the new level and remaining XP after adding [amount] XP.
  /// Returns a tuple of (newLevel, newXp).
  static (int, int) addXp(int currentLevel, int currentXp, int amount) {
    int newXp = currentXp + amount;
    int newLevel = currentLevel;
    int maxXp = getMaxXp(newLevel);

    while (newXp >= maxXp) {
      newXp -= maxXp;
      newLevel++;
      maxXp = getMaxXp(newLevel);
    }

    return (newLevel, newXp);
  }
}

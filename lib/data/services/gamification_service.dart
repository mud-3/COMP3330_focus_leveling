/// Gamification Service
///
/// Core service for calculating game mechanics including XP, levels, health, and badges.
/// Contains all formulas and business rules for the gamification system.
///
/// **Key Responsibilities**:
/// - XP calculation from difficulty and time
/// - Level calculation from accumulated XP
/// - Health management (penalty, consumption, restoration, regeneration)
/// - Category mastery badge assignment
///
/// **XP System**:
/// - Base formula: `difficulty × minutes`
/// - Example: Difficulty 3 (Hard) × 60 minutes = 180 XP
/// - Level progression: Level = 1 + (XP ÷ 200)
/// - Level 1: 0-199 XP
/// - Level 2: 200-399 XP
/// - Level 3: 400-599 XP, etc.
///
/// **Health System**:
/// - Range: 0-100
/// - Work penalty (per minute):
///   - Easy (1): -1 HP/min
///   - Normal (2): -2 HP/min
///   - Hard (3): -3 HP/min
/// - Regeneration: +5 HP/min when resting
/// - Task delay penalty: -10 HP (if late)
///
/// **Category Mastery Badges**:
/// - Rookie: 0-249 XP
/// - Junior: 250-499 XP
/// - Experienced: 500-999 XP
/// - Veteran: 1000-1999 XP
/// - Pro: 2000-2999 XP
/// - Legendary: 3000+ XP
///
/// **Usage**:
/// ```dart
/// final service = GamificationService();
/// final xp = service.calculateXP(3, 60); // 180 XP
/// final level = service.getLevelFromXP(250); // Level 3
/// final badge = service.getCategoryBadge(1500); // "Veteran"
/// ```
class GamificationService {
  // XP Calculation
  int calculateXP(int difficulty, int minutes) {
    return difficulty * minutes; // e.g., Hard (3) x 60min = 180 XP
  }

  int getLevelFromXP(int xp) {
    return 1 + (xp ~/ 200); // Level 2 at 200 XP, Level 3 at 400 XP, etc.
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
    if (xp >= 3000) return 'Legendary';
    if (xp >= 2000) return 'Pro';
    if (xp >= 1000) return 'Veteran';
    if (xp >= 500) return 'Experienced';
    if (xp >= 250) return 'Junior';
    return 'Rookie';
  }
}

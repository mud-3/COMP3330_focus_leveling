/// Achievement Model
///
/// Represents an unlockable achievement in the gamification system.
///
/// **Fields**:
/// - [id]: Unique achievement identifier
/// - [title]: Achievement display name
/// - [description]: How to unlock the achievement
/// - [unlockedAt]: Timestamp when achievement was unlocked (null if locked)
///
/// **Computed Properties**:
/// - [isUnlocked]: Returns true if achievement has been unlocked
class Achievement {
  final String id;
  final String title;
  final String description;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    this.unlockedAt,
  });

  /// Returns true if the achievement has been unlocked
  bool get isUnlocked => unlockedAt != null;

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      unlockedAt: map['unlocked_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['unlocked_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'unlocked_at': unlockedAt?.millisecondsSinceEpoch,
    };
  }
}

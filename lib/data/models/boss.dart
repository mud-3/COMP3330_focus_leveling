/// Boss Model
///
/// Represents a major project or goal with associated milestones.
/// Bosses provide a gamified way to track large, multi-step objectives.
///
/// **Fields**:
/// - [id]: Unique boss identifier
/// - [name]: Boss display name
/// - [description]: Boss description/context
/// - [health]: Current health points (decreases as milestones are completed)
/// - [defeated]: Whether the boss has been defeated
/// - [defeatedAt]: Timestamp when boss was defeated
/// - [startTime]: When work on this boss began
/// - [deadline]: Target completion date
/// - [totalXp]: Total XP earned fighting this boss
/// - [totalTime]: Total time spent in minutes
/// - [milestones]: List of milestones/sub-goals
/// - [iconPath]: Path to boss icon image asset
class Boss {
  final String id;
  final String name;
  final String? description;
  final int health;
  final bool defeated;
  final DateTime? defeatedAt;
  final DateTime? startTime;
  final DateTime? deadline;
  final int totalXp;
  final int totalTime;
  final List<Milestone> milestones;
  final String? iconPath;

  Boss({
    required this.id,
    required this.name,
    this.description,
    this.health = 100,
    this.defeated = false,
    this.defeatedAt,
    this.startTime,
    this.deadline,
    this.totalXp = 0,
    this.totalTime = 0,
    this.milestones = const [],
    this.iconPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'health': health,
      'defeated': defeated ? 1 : 0,
      'defeated_at': defeatedAt?.millisecondsSinceEpoch,
      'start_time': startTime?.millisecondsSinceEpoch,
      'deadline': deadline?.millisecondsSinceEpoch,
      'total_xp': totalXp,
      'total_time': totalTime,
      'icon_path': iconPath,
    };
  }

  static Boss fromMap(
    Map<String, dynamic> map, {
    List<Milestone> milestones = const [],
  }) {
    return Boss(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      health: map['health'] ?? 100,
      defeated: map['defeated'] == 1,
      defeatedAt: map['defeated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['defeated_at'])
          : null,
      startTime: map['start_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['start_time'])
          : null,
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      totalXp: map['total_xp'] ?? 0,
      totalTime: map['total_time'] ?? 0,
      milestones: milestones,
      iconPath: map['icon_path'],
    );
  }

  Boss copyWith({
    String? id,
    String? name,
    String? description,
    int? health,
    bool? defeated,
    DateTime? defeatedAt,
    DateTime? startTime,
    DateTime? deadline,
    int? totalXp,
    int? totalTime,
    List<Milestone>? milestones,
    String? iconPath,
  }) {
    return Boss(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      health: health ?? this.health,
      defeated: defeated ?? this.defeated,
      defeatedAt: defeatedAt ?? this.defeatedAt,
      startTime: startTime ?? this.startTime,
      deadline: deadline ?? this.deadline,
      totalXp: totalXp ?? this.totalXp,
      totalTime: totalTime ?? this.totalTime,
      milestones: milestones ?? this.milestones,
      iconPath: iconPath ?? this.iconPath,
    );
  }
}

/// Milestone Model
///
/// Represents a sub-goal or checkpoint within a Boss.
///
/// **Fields**:
/// - [id]: Unique milestone identifier
/// - [bossId]: Reference to parent boss
/// - [description]: Milestone description
/// - [isCompleted]: Completion status
/// - [deadline]: Optional target completion date
/// - [orderIndex]: Display order within boss (0-based)
/// - [xpReward]: XP awarded upon completion
class Milestone {
  final String id;
  final String bossId;
  final String description;
  final bool isCompleted;
  final DateTime? deadline;
  final int orderIndex;
  final int xpReward;

  Milestone({
    required this.id,
    required this.bossId,
    required this.description,
    this.isCompleted = false,
    this.deadline,
    this.orderIndex = 0,
    this.xpReward = 50,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'boss_id': bossId,
      'description': description,
      'is_completed': isCompleted ? 1 : 0,
      'deadline': deadline?.millisecondsSinceEpoch,
      'order_index': orderIndex,
      'xp_reward': xpReward,
    };
  }

  static Milestone fromMap(Map<String, dynamic> map) {
    return Milestone(
      id: map['id'],
      bossId: map['boss_id'],
      description: map['description'],
      isCompleted: map['is_completed'] == 1,
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      orderIndex: map['order_index'] ?? 0,
      xpReward: map['xp_reward'] ?? 50,
    );
  }

  Milestone copyWith({
    String? id,
    String? bossId,
    String? description,
    bool? isCompleted,
    DateTime? deadline,
    int? orderIndex,
    int? xpReward,
  }) {
    return Milestone(
      id: id ?? this.id,
      bossId: bossId ?? this.bossId,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      deadline: deadline ?? this.deadline,
      orderIndex: orderIndex ?? this.orderIndex,
      xpReward: xpReward ?? this.xpReward,
    );
  }
}

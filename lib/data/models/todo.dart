class Todo {
  final int? id;
  final String title;
  final int? categoryId; // NEW: Foreign key
  final String? categoryName; // Transient: Joined from DB
  final int? categoryColor; // Transient
  final int? categoryIcon; // Transient
  final int priority; // 1=Low, 2=Medium, 3=High
  final int difficulty; // 1–3 (RPG difficulty)
  final int estimatedTime; // minutes
  final DateTime? deadline; // NEW: due date
  final bool completed;
  final DateTime? completedDate;
  final String? bossId; // NEW: Link to Boss
  final String? bossName; // Transient: Joined from DB
  final String? bossIconPath; // Transient: Joined from DB

  Todo({
    this.id,
    required this.title,
    this.categoryId,
    this.categoryName,
    this.categoryColor,
    this.categoryIcon,
    this.priority = 2,
    this.difficulty = 3,
    this.estimatedTime = 30,
    this.deadline,
    this.completed = false,
    this.completedDate,
    this.bossId,
    this.bossName,
    this.bossIconPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category_id': categoryId,
      'priority': priority,
      'difficulty': difficulty,
      'estimated_time': estimatedTime,
      'deadline': deadline?.millisecondsSinceEpoch,
      'completed': completed ? 1 : 0,
      'completed_date': completedDate?.toIso8601String(),
      'boss_id': bossId,
    };
  }

  static Todo fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      categoryId: map['category_id'],
      categoryName: map['category_name'], // Needs JOIN in repo
      categoryColor: map['category_color'], // Needs JOIN
      categoryIcon: map['category_icon'], // Needs JOIN
      priority: map['priority'] ?? 2,
      difficulty: map['difficulty'] ?? 3,
      estimatedTime: map['estimated_time'] ?? 30,
      deadline: map['deadline'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['deadline'])
          : null,
      completed: map['completed'] == 1,
      completedDate: map['completed_date'] != null
          ? DateTime.parse(map['completed_date'])
          : null,
      bossId: map['boss_id'],
      bossName: map['boss_name'], // Needs JOIN
      bossIconPath: map['boss_icon_path'], // Needs JOIN
    );
  }

  // Helper: Copy with updates
  Todo copyWith({
    int? id,
    String? title,
    int? categoryId,
    String? categoryName,
    int? categoryColor,
    int? categoryIcon,
    int? priority,
    int? difficulty,
    int? estimatedTime,
    DateTime? deadline,
    bool? completed,
    DateTime? completedDate,
    String? bossId,
    String? bossName,
    String? bossIconPath,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      priority: priority ?? this.priority,
      difficulty: difficulty ?? this.difficulty,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      deadline: deadline ?? this.deadline,
      completed: completed ?? this.completed,
      completedDate: completedDate ?? this.completedDate,
      bossId: bossId ?? this.bossId,
      bossName: bossName ?? this.bossName,
      bossIconPath: bossIconPath ?? this.bossIconPath,
    );
  }
}

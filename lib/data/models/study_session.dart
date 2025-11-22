class StudySession {
  final int? id;
  final int? todoId;
  final int? categoryId;
  final String? categoryName; // Transient
  final DateTime startTime;
  final DateTime? endTime;
  final int duration; // minutes
  final int xpEarned;

  StudySession({
    this.id,
    this.todoId,
    this.categoryId,
    this.categoryName,
    required this.startTime,
    this.endTime,
    this.duration = 0,
    this.xpEarned = 0,
  });

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'],
      todoId: map['todo_id'],
      categoryId: map['category_id'],
      categoryName: map['category_name'], // Needs JOIN
      startTime: DateTime.fromMillisecondsSinceEpoch(map['start_time']),
      endTime: map['end_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['end_time'])
          : null,
      duration: map['duration'] ?? 0,
      xpEarned: map['xp_earned'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'todo_id': todoId,
      'category_id': categoryId,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime?.millisecondsSinceEpoch,
      'duration': duration,
      'xp_earned': xpEarned,
    };
  }

  StudySession copyWith({
    int? id,
    int? todoId,
    int? categoryId,
    String? categoryName,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    int? xpEarned,
  }) {
    return StudySession(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }
}

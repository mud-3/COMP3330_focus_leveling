class StudySession {
  final int? id;
  final int? todoId;
  final String subject;
  final DateTime startTime;
  final DateTime? endTime;
  final int duration; // minutes
  final int xpEarned;

  StudySession({
    this.id,
    this.todoId,
    required this.subject,
    required this.startTime,
    this.endTime,
    this.duration = 0,
    this.xpEarned = 0,
  });

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'],
      todoId: map['todo_id'],
      subject: map['subject'] ?? 'General',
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
      'subject': subject,
      'start_time': startTime.millisecondsSinceEpoch,
      'end_time': endTime?.millisecondsSinceEpoch,
      'duration': duration,
      'xp_earned': xpEarned,
    };
  }

  StudySession copyWith({
    int? id,
    int? todoId,
    String? subject,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    int? xpEarned,
  }) {
    return StudySession(
      id: id ?? this.id,
      todoId: todoId ?? this.todoId,
      subject: subject ?? this.subject,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      xpEarned: xpEarned ?? this.xpEarned,
    );
  }
}
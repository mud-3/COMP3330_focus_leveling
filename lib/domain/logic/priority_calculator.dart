import '../../data/models/todo.dart';

class PriorityCalculator {
  /// Priority Score = Deadline urgency + Difficulty + Time pressure
  static double calculatePriorityScore(Todo task) {
    double score = 0.0;

    // 1. Deadline urgency (0–100)
    if (task.deadline != null) {
      final hoursLeft = task.deadline!.difference(DateTime.now()).inHours;
      if (hoursLeft <= 0) {
        score += 100; // Overdue
      } else if (hoursLeft <= 24) {
        score += 80;
      } else if (hoursLeft <= 72) {
        score += 50;
      } else {
        score += 20;
      }
    }

    // 2. Difficulty (1–5 → 10–50)
    score += task.difficulty * 10;

    // 3. Time pressure (long task = higher priority if deadline near)
    if (task.deadline != null && task.estimatedTime > 0) {
      final hoursLeft = task.deadline!.difference(DateTime.now()).inHours;
      if (hoursLeft > 0 && task.estimatedTime / 60 > hoursLeft * 0.8) {
        score += 30; // Too long for time left
      }
    }

    return score;
  }
}

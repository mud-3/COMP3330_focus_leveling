import 'dart:math';
import '../data/models/todo.dart';
import '../data/models/category.dart';
import '../data/repository/task_repository.dart';
import '../data/repository/session_repository.dart';
import '../data/repository/user_repository.dart';
import '../data/repository/category_repository.dart';

class TestDataGenerator {
  final TaskRepository _taskRepo;
  final SessionRepository _sessionRepo;
  final CategoryRepository _categoryRepo;
  final Random _random = Random();

  TestDataGenerator({
    required TaskRepository taskRepo,
    required SessionRepository sessionRepo,
    required UserRepository userRepo,
    required CategoryRepository categoryRepo,
  }) : _taskRepo = taskRepo,
       _sessionRepo = sessionRepo,
       _categoryRepo = categoryRepo;

  Future<void> generateTestData() async {
    // 1. Get Categories
    final categories = await _categoryRepo.getCategories();
    if (categories.isEmpty) return;

    // 2. Generate Past Sessions & Completed Tasks (Last 60 days / 2 months)
    // Create realistic scattered work pattern:
    // - Few days (10%): No work (0 sessions)
    // - Some days (20%): Light work (1-2 sessions)
    // - Most days (50%): Normal work (3-4 sessions)
    // - Some days (20%): Heavy work (5-7 sessions)
    final now = DateTime.now();

    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      final rand = _random.nextDouble();
      int sessionsCount;

      if (rand < 0.10) {
        // 10% - No work day
        sessionsCount = 0;
      } else if (rand < 0.30) {
        // 20% - Light work day (1-2 sessions)
        sessionsCount = _random.nextInt(2) + 1;
      } else if (rand < 0.80) {
        // 50% - Normal work day (3-4 sessions)
        sessionsCount = _random.nextInt(2) + 3;
      } else {
        // 20% - Heavy work day (5-7 sessions)
        sessionsCount = _random.nextInt(3) + 5;
      }

      // Track used time slots for this day to prevent overlaps
      final usedSlots = <({DateTime start, DateTime end})>[];

      for (int j = 0; j < sessionsCount; j++) {
        await _createSessionAndTask(date, categories, usedSlots);
      }
    }

    // 3. Generate Upcoming Tasks (9 combinations of difficulty 1-3 and time 30/60/90 min)
    final deadline = DateTime.now().add(const Duration(days: 2));
    for (int difficulty = 1; difficulty <= 3; difficulty++) {
      for (int timeMultiplier = 1; timeMultiplier <= 3; timeMultiplier++) {
        final estimatedTime = timeMultiplier * 30; // 30, 60, 90 minutes
        await _createUpcomingTask(categories, difficulty, estimatedTime, deadline);
      }
    }
  }

  Future<void> _createSessionAndTask(
    DateTime date,
    List<Category> categories,
    List<({DateTime start, DateTime end})> usedSlots,
  ) async {
    final category = categories[_random.nextInt(categories.length)];

    // More varied session durations:
    // - 40% short sessions (15-40 mins)
    // - 40% medium sessions (45-75 mins)
    // - 20% long sessions (90-180 mins)
    int durationMins;
    final rand = _random.nextDouble();
    if (rand < 0.40) {
      durationMins = 15 + _random.nextInt(26); // 15-40 mins
    } else if (rand < 0.80) {
      durationMins = 45 + _random.nextInt(31); // 45-75 mins
    } else {
      durationMins = 90 + _random.nextInt(91); // 90-180 mins
    }

    // Try to find a non-overlapping time slot (max 20 attempts)
    DateTime? startTime;
    DateTime? endTime;
    int attempts = 0;

    while (attempts < 20) {
      // Create a session with more varied start times throughout the day
      // Morning (6-9), Mid-morning (9-12), Afternoon (12-17), Evening (17-23)
      final hourStart = 6 + _random.nextInt(17); // 6 AM to 11 PM
      final minuteStart = _random.nextInt(60);
      final proposedStart = DateTime(
        date.year,
        date.month,
        date.day,
        hourStart,
        minuteStart,
      );
      final proposedEnd = proposedStart.add(Duration(minutes: durationMins));

      // Check if this time slot overlaps with any existing sessions
      bool hasOverlap = false;
      for (final slot in usedSlots) {
        // Check if proposed session overlaps with existing slot
        if ((proposedStart.isBefore(slot.end) && proposedEnd.isAfter(slot.start))) {
          hasOverlap = true;
          break;
        }
      }

      if (!hasOverlap) {
        startTime = proposedStart;
        endTime = proposedEnd;
        break;
      }

      attempts++;
    }

    // If we couldn't find a non-overlapping slot after 20 attempts, skip this session
    if (startTime == null || endTime == null) {
      return;
    }

    // Add this slot to the used slots list
    usedSlots.add((start: startTime, end: endTime));

    // Create a completed task
    final task = Todo(
      title: '${category.name} - Session',
      categoryId: category.id,
      difficulty: _random.nextInt(3) + 1,
      estimatedTime: durationMins,
      completed: true,
      completedDate: date,
      deadline: date,
    );
    await _taskRepo.addTask(task);


    // Use recordManualSession which handles XP calculation internally
    await _sessionRepo.recordManualSession(
      categoryId: category.id!,
      sessionName: 'Deep Work: ${category.name}',
      difficulty: task.difficulty,
      startTime: startTime,
      endTime: endTime,
    );
  }

  Future<void> _createUpcomingTask(
    List<Category> categories,
    int difficulty,
    int estimatedTime,
    DateTime deadline,
  ) async {
    final category = categories[_random.nextInt(categories.length)];

    final task = Todo(
      title: 'Focused ${category.name} session',
      categoryId: category.id,
      difficulty: difficulty,
      estimatedTime: estimatedTime,
      completed: false,
      deadline: deadline,
    );
    await _taskRepo.addTask(task);
  }
}

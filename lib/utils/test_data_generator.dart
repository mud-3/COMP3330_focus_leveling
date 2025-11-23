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
  final UserRepository _userRepo;
  final CategoryRepository _categoryRepo;
  final Random _random = Random();

  TestDataGenerator({
    required TaskRepository taskRepo,
    required SessionRepository sessionRepo,
    required UserRepository userRepo,
    required CategoryRepository categoryRepo,
  }) : _taskRepo = taskRepo,
       _sessionRepo = sessionRepo,
       _userRepo = userRepo,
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

    for (int i = 0; i < 60; i++) {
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

      for (int j = 0; j < sessionsCount; j++) {
        await _createSessionAndTask(date, categories);
      }
    }

    // 3. Generate Upcoming Tasks (only a few)
    for (int i = 0; i < 5; i++) {
      await _createUpcomingTask(categories);
    }

    // 4. Update User Stats (Recalculate from DB)
    // For now, we just add some random XP to simulate progress if not fully calculated
    // But ideally, the app should recalculate based on history.
    // Let's just ensure the user has some level.
    final user = await _userRepo.getUser();
    int newXp = user.xp + 500 + _random.nextInt(1000);
    int newLevel = (newXp / 1000).floor() + 1;
    await _userRepo.updateUser(user.copyWith(xp: newXp, level: newLevel));
    }

  Future<void> _createSessionAndTask(
    DateTime date,
    List<Category> categories,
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

    // Create a completed task
    final task = Todo(
      title: 'Study ${category.name} - Session',
      categoryId: category.id,
      difficulty: _random.nextInt(3) + 1,
      estimatedTime: durationMins,
      completed: true,
      completedDate: date,
      deadline: date,
    );
    await _taskRepo.addTask(task);

    // Create a session with more varied start times throughout the day
    // Morning (6-9), Mid-morning (9-12), Afternoon (12-17), Evening (17-23)
    final hourStart = 6 + _random.nextInt(17); // 6 AM to 11 PM
    final minuteStart = _random.nextInt(60);
    final startTime = DateTime(
      date.year,
      date.month,
      date.day,
      hourStart,
      minuteStart,
    );
    final endTime = startTime.add(Duration(minutes: durationMins));

    // Use recordManualSession which handles XP calculation internally
    await _sessionRepo.recordManualSession(
      categoryId: category.id!,
      sessionName: 'Deep Work: ${category.name}',
      difficulty: task.difficulty,
      startTime: startTime,
      endTime: endTime,
    );
  }

  Future<void> _createUpcomingTask(List<Category> categories) async {
    final category = categories[_random.nextInt(categories.length)];
    final durationMins = 30 + _random.nextInt(60);

    final task = Todo(
      title: 'Prepare for ${category.name} Exam',
      categoryId: category.id,
      difficulty: _random.nextInt(3) + 1,
      estimatedTime: durationMins,
      completed: false,
      deadline: DateTime.now().add(Duration(days: _random.nextInt(7) + 1)),
    );
    await _taskRepo.addTask(task);
  }
}

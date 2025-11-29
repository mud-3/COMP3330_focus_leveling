/// Test Data Generator
///
/// Generates realistic test data for development and testing purposes.
/// Creates a variety of tasks, sessions, categories, and bosses to simulate
/// real user activity over a 60-day period.
///
/// **Generated Data**:
/// - Past 60 days of sessions with realistic work patterns:
///   - 10% no-work days (0 sessions)
///   - 20% light days (1-2 sessions)
///   - 50% normal days (3-4 sessions)
///   - 20% heavy days (5-7 sessions)
/// - Session durations: 40% short (15-40min), 40% medium (45-75min), 20% long (90-180min)
/// - 9 upcoming tasks covering all difficulty/time combinations
/// - COMP3330 boss with 6 milestones
///
/// **Important**: Includes overlap prevention to ensure realistic calendar display.
library;
import 'dart:math';
import 'package:uuid/uuid.dart';
import '../data/models/todo.dart';
import '../data/models/category.dart';
import '../data/models/boss.dart';
import '../data/repository/task_repository.dart';
import '../data/repository/session_repository.dart';
import '../data/repository/user_repository.dart';
import '../data/repository/category_repository.dart';
import '../data/repository/boss_repository.dart';

class TestDataGenerator {
  final TaskRepository _taskRepo;
  final SessionRepository _sessionRepo;
  final CategoryRepository _categoryRepo;
  final BossRepository _bossRepo;
  final Random _random = Random();
  final Uuid _uuid = const Uuid();

  TestDataGenerator({
    required TaskRepository taskRepo,
    required SessionRepository sessionRepo,
    required UserRepository userRepo,
    required CategoryRepository categoryRepo,
    required BossRepository bossRepo,
  }) : _taskRepo = taskRepo,
       _sessionRepo = sessionRepo,
       _categoryRepo = categoryRepo,
       _bossRepo = bossRepo;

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
      for (int estimatedTime = 1; estimatedTime <= 3; estimatedTime++) {
        await _createUpcomingTask(
          categories,
          difficulty,
          estimatedTime,
          deadline,
        );
      }
    }

    // 4. Create COMP3330 Boss with milestones
    await _createCOMP3330Boss();
  }

  Future<void> _createCOMP3330Boss() async {
    final bossId = _uuid.v4();

    // Create milestones
    final milestones = [
      Milestone(
        id: _uuid.v4(),
        bossId: bossId,
        description: 'Revise all tutorials exercises',
        orderIndex: 0,
        xpReward: 50,
      ),
      Milestone(
        id: _uuid.v4(),
        bossId: bossId,
        description: 'Group Project Presentation',
        orderIndex: 1,
        xpReward: 50,
      ),
      Milestone(
        id: _uuid.v4(),
        bossId: bossId,
        description: 'Finish the project app',
        orderIndex: 2,
        xpReward: 50,
      ),
      Milestone(
        id: _uuid.v4(),
        bossId: bossId,
        description: 'Project Report',
        orderIndex: 3,
        xpReward: 50,
      ),
      Milestone(
        id: _uuid.v4(),
        bossId: bossId,
        description: 'Final Great Lock In Grinding',
        orderIndex: 4,
        xpReward: 50,
      ),
      Milestone(
        id: _uuid.v4(),
        bossId: bossId,
        description: 'Final Exam',
        orderIndex: 5,
        xpReward: 50,
      ),
    ];

    // Create the boss
    final boss = Boss(
      id: bossId,
      name: 'COMP3330',
      description: 'best CS course',
      health: 100,
      defeated: false,
      startTime: DateTime.now(),
      deadline: DateTime(2025, 12, 19), // 19/12/2025
      totalXp: 0,
      totalTime: 0,
      milestones: milestones,
      iconPath: 'assets/images/monster/monster_1.png', // First icon
    );

    await _bossRepo.addBoss(boss);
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
        if ((proposedStart.isBefore(slot.end) &&
            proposedEnd.isAfter(slot.start))) {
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

    final difficulty = _random.nextInt(3) + 1;
    // Use recordManualSession which handles XP calculation internally
    await _sessionRepo.recordManualSession(
      categoryId: category.id!,
      sessionName: 'Deep Work: ${category.name}',
      difficulty: difficulty,
      startTime: startTime,
      endTime: endTime,
    );

    // Add XP to category (recordManualSession doesn't do this)
    final xpEarned = difficulty * durationMins;
    await _categoryRepo.addXpToCategory(category.id!, xpEarned);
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

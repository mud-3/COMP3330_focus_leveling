import 'package:flutter/material.dart';
import 'data/local/database/database_helper.dart';
import 'data/local/model/todo.dart';
import 'data/local/repository/break_repository.dart';
import 'data/local/repository/session_repository.dart';
import 'data/local/repository/task_repository.dart';
import 'data/local/repository/achievement_repository.dart';
import 'data/local/repository/analytics_repository.dart';
import 'data/local/repository/boss_repository.dart';
import 'data/local/repository/user_repository.dart';
import 'data/local/repository/world_repository.dart';
import 'data/local/view/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final userRepo = UserRepository();
  final analyticsRepo = AnalyticsRepository();
  final achRepo = AchievementRepository();
  final bossRepo = BossRepository();
  final worldRepo = WorldRepository();
  final sessionRepo = SessionRepository();
  final taskRepo = TaskRepository();
  final breakRepo = BreakRepository();
  // Test DB
  final dbHelper = DatabaseHelper.instance;
  final db = await dbHelper.database;
  print("Database ready!");

  // Test: Insert a todo
  final testTodo = Todo(
    title: "Finish COMP3330 Project",
    subject: "Software Engineering",
    priority: 3,
    difficulty: 5,
    estimatedTime: 120,
    deadline: DateTime.now().add(Duration(days: 3)),
  );

  final id = await DatabaseHelper.instance.addTodo(testTodo);
  print("Added Todo ID: $id");
  // Test User
  var user = await userRepo.getUser();
  print("User: Level ${user.level}, XP: ${user.xp}, Health: ${user.health}");

  // Simulate XP gain
  final xpGain = userRepo.calculateXP(3, 60); // Hard task, 60min
  final newXp = user.xp + xpGain;
  final newLevel = userRepo.getLevelFromXP(newXp);

  // Use copyWith() instead of mutating
  user = user.copyWith(
    xp: newXp,
    level: newLevel,
  );

  await userRepo.updateUser(user);
  print("XP +$xpGain → Level ${user.level}");
  // Test Streak system & gain XP & analysis function
  // 1. Daily streak
  print("Streak: ${user.streak} days");

  // 2. Complete a task
  user = await userRepo.completeTask(
    difficulty: 4,
    minutes: 45,
    onTime: true,
  );
  print("Task done! XP: ${user.xp}, Level: ${user.level}, Health: ${user.health}");

  // 3. Analytics
  final hoursBySubject = await analyticsRepo.getWeeklyHoursBySubject();
  print("Weekly hours: $hoursBySubject");

  final completionRate = await analyticsRepo.getCompletionRate();
  print("Completion rate: ${completionRate.toStringAsFixed(1)}%");
  // Test Zones and Boss
  // 1. Level up to unlock zones
  user = await userRepo.addXP(5, 120); // +60 → 120 XP → Level 2
  await worldRepo.unlockZone('library', user.level);

  // 2. Unlock achievement
  await achRepo.checkTimeAchievements(DateTime.now());

  // 3. Spawn boss if overdue
  await userRepo.checkProcrastinationBoss();

  // Start session
  final session = await sessionRepo.startSession(
    todoId: 1,
    subject: "Math",
  );
  print("Session started: ID ${session.id}");

  // Simulate 25 min study
  await Future.delayed(Duration(minutes: 25));

  // End session
  final completedSession = await sessionRepo.endSession(
    sessionId: session.id!,
    difficulty: 4,
  );
  print("Session ended: ${completedSession.duration} min, ${completedSession.xpEarned} XP");

  // Update user
  print("User updated: XP ${user.xp}, Health ${user.health}, Hours ${user.totalHours.toStringAsFixed(1)}");

  // Insert test tasks
  await dbHelper.addTodo(Todo(
    title: "Math HW",
    subject: "Math",
    difficulty: 4,
    estimatedTime: 90,
    deadline: DateTime.now().add(Duration(hours: 2)),
  ));
  await dbHelper.addTodo(Todo(
    title: "Read Chapter",
    subject: "English",
    difficulty: 2,
    estimatedTime: 30,
    deadline: DateTime.now().add(Duration(days: 3)),
  ));

  // Get prioritized
  final tasks = await taskRepo.getPrioritizedTasks();
  if (tasks.isNotEmpty) {
    final first = tasks.first;
    // call private method via dynamic (only for demo)
    final score = (taskRepo as dynamic)._calculatePriorityScore(first);
    print("Do First → ${first.title} (Score: $score)");
  }
  print("Next → ${tasks.last.title}");

  // Reduce health to <30
  user = user.copyWith(health: 20);
  await userRepo.updateUser(user);

  // Trigger break
  await breakRepo.triggerBreakAlert();

  // Verify restore
  user = await userRepo.getUser();
  print("Health after break: ${user.health}%");

  runApp(const FocusLevelingApp());
}

class FocusLevelingApp extends StatelessWidget {
  const FocusLevelingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Focus Leveling',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}
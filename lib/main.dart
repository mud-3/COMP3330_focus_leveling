import 'package:flutter/material.dart';
import 'package:focus_leveling/view/home_screen.dart';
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
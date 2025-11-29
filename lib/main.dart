/// Focus Leveling App
///
/// A gamified productivity and study tracking application that helps users
/// level up their focus and complete tasks through an RPG-inspired system.
///
/// **Core Features**:
/// - Task management with difficulty levels and deadlines
/// - Study session tracking with XP rewards
/// - Category mastery system
/// - Boss battles (major projects with milestones)
/// - Achievement system
/// - Analytics and progress tracking
///
/// **Architecture**:
/// - Uses Provider for state management
/// - MVVM pattern with ViewModels
/// - SQLite for local data persistence
/// - Neobrutalism UI design
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:focus_leveling/viewmodels/boss_viewmodel.dart';
import 'viewmodels/user_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'viewmodels/session_viewmodel.dart';
import 'viewmodels/analytics_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/category_viewmodel.dart';
import 'package:provider/provider.dart';
import 'views/screens/home.dart';

void main() {
  runApp(const FocusLevelingApp());
}

class FocusLevelingApp extends StatelessWidget {
  const FocusLevelingApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(
          create: (context) => TodoListViewModel(
            userViewModel: Provider.of<UserViewModel>(context, listen: false),
          ),
        ),
        ChangeNotifierProvider(create: (_) => SessionViewModel()),
        ChangeNotifierProvider(create: (_) => AnalyticsViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => BossViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Focus Leveling',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const Home(),
      ),
    );
  }
}

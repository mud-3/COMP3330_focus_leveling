import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'viewmodels/user_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'viewmodels/session_viewmodel.dart';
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
        SystemUiOverlayStyle(statusBarColor: Colors.transparent));
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TodoListViewModel()),
        ChangeNotifierProvider(create: (_) => SessionViewModel()),
        ChangeNotifierProvider(create: (_) => UserViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Focus Leveling',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: Home(),
      ),
    );

  }
}
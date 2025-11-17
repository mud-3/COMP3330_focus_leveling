import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'viewmodels/task_viewmodel.dart';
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
    return ChangeNotifierProvider(
      create: (_) => TodoListViewModel(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Focus Leveling',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: Home(),
      ),
    );
  }
}
// lib/screens/home.dart
import 'package:flutter/material.dart';
import 'package:johnhw/screens/taskInfo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/todo.dart';
import '../constants/colors.dart';
import '../widgets/todo_item.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // -----------------------------------------------------------------
  // Bottom navigation
  // -----------------------------------------------------------------
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  // -----------------------------------------------------------------
  // XP System
  // -----------------------------------------------------------------
  int currentXp = 245;
  int maxXp = 1000;
  int level = 12;

  @override
  void initState() {
    super.initState();
    _loadXpData();
    _pages = <Widget>[
      _buildHomePage(),
      const Center(child: Text('Business', style: TextStyle(fontSize: 30))),
      const Center(child: Text('School', style: TextStyle(fontSize: 30))),
      const Center(child: Text('Settings', style: TextStyle(fontSize: 30))),
    ];
  }

  Future<void> _loadXpData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentXp = prefs.getInt('xp') ?? 245;
      maxXp = prefs.getInt('maxXp') ?? 1000;
      level = prefs.getInt('level') ?? 12;
    });
  }

  Future<void> _saveXp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', currentXp);
    await prefs.setInt('maxXp', maxXp);
    await prefs.setInt('level', level);
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  // -----------------------------------------------------------------
  // Daily Check-in
  // -----------------------------------------------------------------
  Future<void> _handleCheckIn() async {
    final prefs = await SharedPreferences.getInstance();
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final String? lastCheckIn = prefs.getString('lastCheckIn');

    if (lastCheckIn == today) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already checked in today!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      currentXp += 50;
      if (currentXp >= maxXp) {
        currentXp -= maxXp;
        level += 1;
        maxXp = (maxXp * 1.5).round();
      }
    });

    await prefs.setString('lastCheckIn', today);
    await _saveXp();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.star, color: Colors.amber),
            SizedBox(width: 8),
            Text('+50 XP Check-in successful!'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // -----------------------------------------------------------------
  // Home Page UI
  // -----------------------------------------------------------------
  Widget _buildHomePage() {
    final todosList = ToDo.todoList();
    List<ToDo> _foundToDo = [];
    final _todoController = TextEditingController();
    _foundToDo = todosList;

    void _handleViewItem(String id) {
      final todo = todosList.firstWhere((e) => e.id == id);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ToDoDetailPage(todo: todo)),
      );
    }

    void _deleteToDoItem(String id) {
      setState(() {
        todosList.removeWhere((item) => item.id == id);
      });
    }

    void _addToDoItem(String text) {
      setState(() {
        todosList.add(ToDo(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          dateTime: DateTime.now(),
          type: "work",
          todoText: text,
        ));
      });
      _todoController.clear();
    }

    void _runFilter(String keyword) {
      List<ToDo> results = keyword.isEmpty
          ? todosList
          : todosList
          .where((item) => item.todoText!
          .toLowerCase()
          .contains(keyword.toLowerCase()))
          .toList();
      setState(() => _foundToDo = results);
    }

    return Scaffold(
      backgroundColor: tdBGColor,
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Column(
              children: [
                // XP BAR FIRST
                _buildXpBar(),
                // SEARCH BAR UNDER XP BAR
                _searchBox(_runFilter),
                Expanded(
                  child: ListView(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 20, bottom: 20),
                        child: Text(
                          'Upcoming Task',
                          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
                        ),
                      ),
                      for (ToDo todo in _foundToDo.reversed)
                        ToDoItem(
                          todo: todo,
                          onEditItem: null,
                          onViewItem: null,
                          onToDoChanged: (_) => _handleViewItem(todo.id!),
                          onDeleteItem: (_) => _deleteToDoItem(todo.id!),
                        ),
                    ],
                  ),
                )
              ],
            ),
          ),
          // Add button
          Align(
            alignment: Alignment.bottomCenter,
            child: Row(children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20, right: 20, left: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: const [
                      BoxShadow(color: Colors.grey, blurRadius: 10, spreadRadius: 0)
                    ],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _todoController,
                    decoration: const InputDecoration(
                        hintText: 'Add a new todo item', border: InputBorder.none),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 20, right: 20),
                child: ElevatedButton(
                  onPressed: () => _addToDoItem(_todoController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tdBlue,
                    minimumSize: const Size(60, 60),
                    elevation: 10,
                  ),
                  child: const Text('+', style: TextStyle(fontSize: 40)),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------------
  // XP Bar
  // -----------------------------------------------------------------
  Widget _buildXpBar() {
    double progress = currentXp / maxXp;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Text(
            'Lv. $level',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: tdBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(tdBlue),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$currentXp / $maxXp XP',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------------
  // Search Box
  // -----------------------------------------------------------------
  Widget _searchBox(ValueChanged<String> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        onChanged: onChanged,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.zero,
          prefixIcon: Icon(Icons.search, color: tdBlack, size: 20),
          prefixIconConstraints: BoxConstraints(maxHeight: 20, minWidth: 25),
          border: InputBorder.none,
          hintText: 'Search',
          hintStyle: TextStyle(color: tdGrey),
        ),
      ),
    );
  }

  // -----------------------------------------------------------------
  // AppBar with Check-in Button
  // -----------------------------------------------------------------
  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: tdBGColor,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Welcome, User'),
          Row(
            children: [
              // CHECK-IN BUTTON: Icon + Text
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: ElevatedButton.icon(
                  onPressed: _handleCheckIn,
                  icon: const Icon(Icons.card_giftcard, size: 20),
                  label: const Text(
                    'Check In',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tdBlue.withOpacity(0.15),
                    foregroundColor: tdBlue,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              // Avatar
              Container(
                height: 40,
                width: 40,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('assets/images/avatar.jpeg'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -----------------------------------------------------------------
  // Final Scaffold
  // -----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Business'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'School'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.amber[800],
        onTap: _onItemTapped,
      ),
    );
  }
}
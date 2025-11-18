import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/data/models/todo.dart';
import '../constants/colors.dart';
import '../widgets/todo_item.dart';
import '../../viewmodels/task_viewmodel.dart';
import 'work_session_screen.dart';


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
      // Home page will be built in build() to get latest provider
      Container(),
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
  // Add Task Modal
  // -----------------------------------------------------------------
  void _showAddTaskModal(BuildContext context, TodoListViewModel viewModel) {
    final titleController = viewModel.titleController;
    int difficulty = 2;
    int estimatedTime = 2;
    String? subject;
    DateTime? deadline;
    final List<String> subjects = [
      'Work', 'Personal', 'Sports', 'Health', 'Study', 'Travel', 'relaxation', 'Other'
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 20, right: 20, top: 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40, height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Text('Add New Task', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Difficulty Slider
                    const Text('Difficulty'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Easy'),
                        const Text('Normal'),
                        const Text('Hard'),
                      ],
                    ),
                    Slider(
                      value: difficulty.toDouble(),
                      min: 1,
                      max: 3,
                      divisions: 2,
                      label: difficulty == 1 ? 'Easy' : (difficulty == 2 ? 'Normal' : 'Hard'),
                      onChanged: (val) {
                        setModalState(() => difficulty = val.round());
                      },
                    ),
                    const SizedBox(height: 16),
                    // Estimated Time Slider
                    const Text('Estimated Time'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Short'),
                        const Text('Normal'),
                        const Text('Long'),
                      ],
                    ),
                    Slider(
                      value: estimatedTime.toDouble(),
                      min: 1,
                      max: 3,
                      divisions: 2,
                      label: estimatedTime == 1 ? 'Short' : (estimatedTime == 2 ? 'Normal' : 'Long'),
                      onChanged: (val) {
                        setModalState(() => estimatedTime = val.round());
                      },
                    ),
                    const SizedBox(height: 16),
                    // Subject
                    const Text('Subject'),
                    Wrap(
                      spacing: 8,
                      children: subjects.map((s) => ChoiceChip(
                        label: Text(s),
                        selected: subject == s,
                        onSelected: (selected) {
                          setModalState(() => subject = s);
                        },
                      )).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Deadline
                    Row(
                      children: [
                        const Text('Deadline: '),
                        Text(deadline != null
                            ? '${deadline!.year}-${deadline!.month.toString().padLeft(2, '0')}-${deadline!.day.toString().padLeft(2, '0')}'
                            : 'None'),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: deadline ?? DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) setModalState(() => deadline = picked);
                          },
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await viewModel.addTodoWithDetails(
                                title: titleController.text,
                                difficulty: difficulty,
                                estimatedTime: estimatedTime,
                                subject: subject,
                                deadline: deadline,
                              );
                              Navigator.pop(context);
                            },
                            child: const Text('Add Task'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // -----------------------------------------------------------------
  // Home Page UI (now uses Provider)
  // -----------------------------------------------------------------
// Navigate to Work Session Screen
  void _navigateToWorkSession() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WorkSessionScreen(),
      ),
    );
  }


  Widget _buildHomePage(BuildContext context) {
    return Consumer<TodoListViewModel>(
      builder: (context, viewModel, child) {
        final todos = viewModel.todos;
        final todoController = viewModel.titleController;
        // Search filter state
        List<Todo> filteredTodos = todos;
        // For search
        void _runFilter(String keyword) {
          if (keyword.isEmpty) {
            filteredTodos = todos;
          } else {
            filteredTodos = todos.where((item) => item.title.toLowerCase().contains(keyword.toLowerCase())).toList();
          }
          setState(() {});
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
                    // NAVIGATE TO WORK SESSION BUTTON
                    _navigateToWorkSessionButton(),
                    // SEARCH BAR UNDER XP BAR
                    _searchBox(_runFilter),
                    Expanded(
                      child: ListView(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 20, bottom: 20),
                            child: Text(
                              'Upcoming Quests',
                              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
                            ),
                          ),
                          for (final todo in filteredTodos.reversed)
                            ToDoItem(
                              todo: todo,
                              onEditItem: (_) {},
                              onViewItem: (_) {},
                              onToDoChanged: (_) async {
                                await viewModel.completeTodo(todo);
                              },
                              onDeleteItem: (_) async {
                                await viewModel.deleteTodo(todo.id!);
                              },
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
                      child: GestureDetector(
                        onTap: () => _showAddTaskModal(context, viewModel),
                        child: AbsorbPointer(
                          child: TextField(
                            controller: todoController,
                            decoration: const InputDecoration(
                                hintText: 'Add your new quest', border: InputBorder.none),
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        );
      },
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
          BoxShadow(color: Colors.grey.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 2)),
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

  Widget _navigateToWorkSessionButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: ElevatedButton(
        onPressed: _navigateToWorkSession,
        style: ElevatedButton.styleFrom(
          backgroundColor: tdBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.rocket_launch, size: 24),
            SizedBox(width: 12),
            Text(
              'Start Leveling Up!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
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
                    backgroundColor: tdBlue.withValues(alpha: 0.15),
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
      body: _selectedIndex == 0
          ? _buildHomePage(context)
          : _pages[_selectedIndex],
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


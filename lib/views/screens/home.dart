import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/data/models/todo.dart';
import '../constants/colors.dart';
import '../widgets/todo_item.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../widgets/user_badge.dart';
import 'work_session_screen.dart';
import 'calendar_screen.dart';
import 'analytics_screen.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/record_session_sheet.dart';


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

  @override
  void initState() {
    super.initState();
    // Ensure user data is loaded once widget tree is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserViewModel>().loadUser();
    });
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  // -----------------------------------------------------------------
  // Daily Check-in
  // -----------------------------------------------------------------
  Future<void> _handleCheckIn(UserViewModel userVM) async {
    final success = await userVM.dailyCheckIn();
    if (!mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already checked in today!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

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
  void _showAddTaskModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const AddTaskBottomSheet(),
    );
  }

  // -----------------------------------------------------------------
  // Record Manual Session Modal
  // -----------------------------------------------------------------
  void _showRecordSessionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const RecordSessionBottomSheet(),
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
    return Consumer2<TodoListViewModel, UserViewModel>(
      builder: (context, todoVM, userVM, child) {
        final todos = todoVM.todos;
        List<Todo> filteredTodos = todos;
        void _runFilter(String keyword) {
          if (keyword.isEmpty) {
            filteredTodos = todos;
          } else {
            filteredTodos = todos
                .where((item) => item.title.toLowerCase().contains(keyword.toLowerCase()))
                .toList();
          }
          setState(() {});
        }

        // Separate upcoming (uncompleted) and completed quests
        final upcoming = filteredTodos.where((t) => !t.completed).toList();
        final completed = filteredTodos.where((t) => t.completed).toList();

        return Scaffold(
          backgroundColor: tdBGColor,
          appBar: _buildAppBar(userVM),
          body: Stack(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Column(
                  children: [
                    const UserBadge(),
                    _navigateToWorkSessionButton(),
                    _searchBox(_runFilter),
                    Expanded(
                      child: ListView(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 20, bottom: 12),
                            child: Text(
                              'Upcoming Quests',
                              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w500),
                            ),
                          ),
                          for (final todo in upcoming.reversed)
                            ToDoItem(
                              todo: todo,
                              onEditItem: (_) {},
                              onViewItem: (_) {},
                              onToDoChanged: (_) async {
                                await todoVM.toggleTodo(todo);
                              },
                              onDeleteItem: (_) async {
                                await todoVM.deleteTodo(todo.id!);
                              },
                            ),
                          if (completed.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const Text(
                              'Completed Quests',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: tdGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (final todo in completed.reversed)
                              ToDoItem(
                                todo: todo,
                                onEditItem: (_) {},
                                onViewItem: (_) {},
                                onToDoChanged: (_) async {
                                  await todoVM.toggleTodo(todo);
                                },
                                onDeleteItem: (_) async {
                                  await todoVM.deleteTodo(todo.id!);
                                },
                              ),
                          ],
                        ],
                      ),
                    )
                  ],
                ),
              ),
              // Add button
              Align(
                alignment: Alignment.bottomCenter,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20, right: 10, left: 20),
                        child: ElevatedButton.icon(
                          onPressed: () => _showAddTaskModal(context),
                          icon: const Icon(Icons.add_task),
                          label: const Text('Add Quest'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: tdBlack,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20, right: 20, left: 10),
                        child: ElevatedButton.icon(
                          onPressed: () => _showRecordSessionModal(context),
                          icon: const Icon(Icons.history_edu),
                          label: const Text('Record Session'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tdBlue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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
  AppBar _buildAppBar(UserViewModel userVM) {
    final name = userVM.user?.name ?? 'Warrior';
    return AppBar(
      backgroundColor: tdBGColor,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Welcome, $name'),
          Row(
            children: [
              // CHECK-IN BUTTON: Icon + Text
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: ElevatedButton.icon(
                  onPressed: () => _handleCheckIn(userVM),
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
                  child: Image.asset('assets/images/avatar.png'),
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
    // Build pages dynamically
    final pages = <Widget>[
      _buildHomePage(context),
      const CalendarScreen(),
      const AnalyticsScreen(),
      const Center(child: Text('Settings', style: TextStyle(fontSize: 30))),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.insights), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.amber[800],
        onTap: _onItemTapped,
      ),
    );
  }
}

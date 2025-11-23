import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/data/models/todo.dart';
import '../constants/colors.dart';
import '../widgets/todo_item.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../widgets/user_badge.dart';
import 'work_session_screen.dart';
import 'calendar_screen.dart';
import 'analytics_screen.dart';
import 'boss_detail_screen.dart';
import '../widgets/add_task_modal.dart';
import '../widgets/record_session_modal.dart';
import '../widgets/home_app_bar.dart';
import 'manage_categories_screen.dart';
import 'boss_list_screen.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    super.initState();
    // Ensure user data is loaded once widget tree is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserViewModel>().loadUser();
    });
  }

  void _onItemTapped(int index) {
    context.read<HomeViewModel>().setIndex(index);
  }

  void _showAddTaskModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const AddTaskModal(),
    );
  }

  void _showRecordSessionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const RecordSessionModal(),
    );
  }

  void _navigateToWorkSession() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const WorkSessionScreen()),
    );
  }

  Widget _buildHomePage(BuildContext context) {
    return Consumer<TodoListViewModel>(
      builder: (context, todoVM, child) {
        final todos = todoVM.todos;
        List<Todo> filteredTodos = todos;

        // Separate upcoming (uncompleted) and completed quests
        final upcoming = filteredTodos.where((t) => !t.completed).toList();
        final completed = filteredTodos.where((t) => t.completed).toList();

        return Scaffold(
          backgroundColor: tdBGColor,
          appBar: const HomeAppBar(),
          body: Stack(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 80), // Space for FABs
                  child: Column(
                    children: [
                      const UserBadge(),
                      _navigateToWorkSessionButton(),
                      _buildManageCategoriesButton(context),
                      // Boss Row
                      Consumer<BossViewModel>(
                        builder: (context, bossVM, child) {
                          final activeBosses = bossVM.bosses
                              .where((b) => !b.defeated)
                              .take(3)
                              .toList();
                          if (activeBosses.isEmpty)
                            return const SizedBox.shrink();

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  // Boss List Icon
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const BossListScreen(),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                            radius: 24,
                                            backgroundColor:
                                                Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.list,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'All Bosses',
                                            style: TextStyle(fontSize: 12),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ...activeBosses.map((boss) {
                                    return InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                BossDetailScreen(
                                                  bossId: boss.id,
                                                ),
                                          ),
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(12),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          children: [
                                            CircleAvatar(
                                              radius: 24,
                                              backgroundColor:
                                                  Colors.red.shade100,
                                              child: const Icon(
                                                Icons.whatshot,
                                                color: Colors.red,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              boss.name,
                                              style: const TextStyle(
                                                fontSize: 12,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      const Padding(
                        padding: EdgeInsets.only(top: 10, bottom: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Upcoming Quests',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),

                      // Upcoming Quests (Top 3 + View All)
                      Builder(
                        builder: (context) {
                          // Sort: Time ASC, then Difficulty ASC (Medium Energy Logic)
                          upcoming.sort((a, b) {
                            final timeCompare = a.estimatedTime.compareTo(
                              b.estimatedTime,
                            );
                            if (timeCompare != 0) return timeCompare;
                            return a.difficulty.compareTo(b.difficulty);
                          });

                          final top3 = upcoming.take(3).toList();

                          return Column(
                            children: [
                              for (final todo in top3)
                                ToDoItem(
                                  todo: todo,
                                  onToDoChanged: (_) async {
                                    await todoVM.toggleTodo(todo);
                                  },
                                  onDeleteItem: (_) async {
                                    await todoVM.deleteTodo(todo.id!);
                                  },
                                ),
                              if (upcoming.length > 3)
                                TextButton(
                                  onPressed: () {
                                    // Navigate to full list or expand
                                    // For now, maybe just show a snackbar or simple dialog
                                    // User asked for "View All" button below list
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Full quest list coming soon!',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('View All'),
                                ),
                            ],
                          );
                        },
                      ),

                      if (completed.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        ExpansionTile(
                          title: const Text(
                            'Completed Quests',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: tdGrey,
                            ),
                          ),
                          children: [
                            for (final todo in completed.reversed)
                              ToDoItem(
                                todo: todo,
                                onToDoChanged: (_) async {
                                  await todoVM.toggleTodo(todo);
                                },
                                onDeleteItem: (_) async {
                                  await todoVM.deleteTodo(todo.id!);
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Add button
              Align(
                alignment: Alignment.bottomCenter,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(
                          bottom: 20,
                          right: 10,
                          left: 20,
                        ),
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
                        margin: const EdgeInsets.only(
                          bottom: 20,
                          right: 20,
                          left: 10,
                        ),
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
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManageCategoriesButton(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: OutlinedButton.icon(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ManageCategoriesScreen(),
            ),
          );
          if (context.mounted) {
            context.read<TodoListViewModel>().loadTodos();
          }
        },
        icon: const Icon(Icons.category, color: tdBlue),
        label: const Text('Manage Categories', style: TextStyle(color: tdBlue)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: tdBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final homeVM = context.watch<HomeViewModel>();
    final selectedIndex = homeVM.selectedIndex;

    // Build pages dynamically
    final pages = <Widget>[
      _buildHomePage(context),
      const CalendarScreen(),
      const AnalyticsScreen(),
      const Center(child: Text('Settings', style: TextStyle(fontSize: 30))),
    ];

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        currentIndex: selectedIndex,
        selectedItemColor: Colors.amber[800],
        onTap: _onItemTapped,
      ),
    );
  }
}

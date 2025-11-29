/// Home Screen
///
/// The main dashboard screen of the Focus Leveling app.
/// Displays user profile, upcoming quests, and provides navigation to other features.
///
/// **Features**:
/// - Bottom navigation bar with 5 tabs (Home, Calendar, Analytics, Trophy Room, Settings)
/// - User profile badge with XP and health bars
/// - Quick stats cards (Tasks, Sessions, Streaks)
/// - Upcoming quests list (prioritized)
/// - Completed quests section
/// - Floating action buttons for adding quests and recording sessions
/// - Pull-to-refresh functionality
/// - Daily check-in button in app bar
///
/// **Navigation Tabs**:
/// 1. **Home**: Main dashboard (this screen)
/// 2. **Calendar**: Session history and calendar view
/// 3. **Analytics**: Progress charts and statistics
/// 4. **Trophy Room**: Category mastery and defeated bosses
/// 5. **Settings**: User preferences and app settings
///
/// **Interactions**:
/// - Tap quest card: Navigate to work session screen
/// - Tap "+" FAB: Open add quest modal
/// - Tap record FAB: Open manual session recording modal
/// - Tap "Start Leveling Up": Navigate to task selection for work session
/// - Pull down: Refresh user data and quest list
/// - Toggle quest completion: Click checkbox to mark done/undone
///
/// **State Management**:
/// - Uses multiple ViewModels via Provider:
///   - UserViewModel: User profile and XP
///   - TodoListViewModel: Quest management
///   - HomeViewModel: Navigation state
///   - BossViewModel: Boss/milestone data
///
/// **Layout Sections**:
/// - App bar: Welcome message and check-in button
/// - User badge: Profile, level, XP bar, health bar
/// - Quick stats: 3 cards showing key metrics
/// - Upcoming Quests: Prioritized uncompleted tasks
/// - Completed Quests: Finished tasks (greyed out)
/// - FABs: Add quest and record session buttons
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/data/models/todo.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_card.dart';
import '../widgets/todo_item.dart';
import 'package:focus_leveling/viewmodels/task_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../widgets/user_badge.dart';
import 'work_session_screen.dart';
import 'calendar_screen.dart';
import 'analytics_screen.dart';
import 'boss_detail_screen.dart';
import '../widgets/add_task_modal.dart';

import '../widgets/home_app_bar.dart';
import 'boss_list_screen.dart';
import 'settings_screen.dart';
import 'all_quests_screen.dart';

class Home extends StatefulWidget {
  const Home({super.key});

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
          backgroundColor: NeoTheme.background,
          appBar: const HomeAppBar(),
          body: Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  await context.read<UserViewModel>().loadUser();
                  await context.read<TodoListViewModel>().loadTodos();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 80), // Space for FABs
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Column(
                          children: [
                            const UserBadge(),
                            _navigateToWorkSessionButton(),

                            // Boss Row
                            Consumer<BossViewModel>(
                              builder: (context, bossVM, child) {
                                final activeBosses = bossVM.bosses
                                    .where((b) => !b.defeated)
                                    .take(3)
                                    .toList();
                                // Always show the row to allow access to "All Bosses" button
                                // if (activeBosses.isEmpty) return const SizedBox.shrink();

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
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
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          child: NeoCard(
                                            padding: const EdgeInsets.all(8.0),
                                            color: NeoTheme.white,
                                            child: Column(
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: Colors.black,
                                                      width: 2,
                                                    ),
                                                  ),
                                                  child: CircleAvatar(
                                                    radius: 24,
                                                    backgroundColor: NeoTheme
                                                        .accent
                                                        .withValues(alpha: .2),
                                                    child: const Icon(
                                                      Icons
                                                          .list, // Changed icon to list
                                                      color: NeoTheme.accent,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                const Text(
                                                  // Changed text to 'All Bosses'
                                                  'All Bosses',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(
                                                8.0,
                                              ),
                                              child: Column(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 24,
                                                    backgroundColor:
                                                        Colors.red.shade100,
                                                    child: boss.iconPath != null
                                                        ? ClipOval(
                                                            child: Image.asset(
                                                              boss.iconPath!,
                                                              width: 32,
                                                              height: 32,
                                                              fit: BoxFit
                                                                  .contain,
                                                            ),
                                                          )
                                                        : const Icon(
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
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }),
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
                                    fontWeight: FontWeight.w900,
                                    color: NeoTheme.text,
                                  ),
                                ),
                              ),
                            ),

                            // Upcoming Quests (Top 3 + View All)
                            Builder(
                              builder: (context) {
                                // Default Sort: Time ASC, then Difficulty ASC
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
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const AllQuestsScreen(),
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'View All',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: NeoTheme.primary,
                                          ),
                                        ),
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
                                    color: NeoTheme.text,
                                  ),
                                ), // Added comma here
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
                    ],
                  ),
                ),
              ),
              // Add button
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(
                    bottom: 20,
                    right: 20,
                    left: 20,
                  ),
                  child: NeoButton(
                    onPressed: () => _showAddTaskModal(context),
                    icon: Icons.add_task,
                    label: 'Add Quest',
                    color: NeoTheme.white,
                    textColor: Colors.black,
                  ),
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
      child: NeoButton(
        onPressed: _navigateToWorkSession,
        icon: Icons.rocket_launch,
        label: 'Start Leveling Up!',
        color: NeoTheme.primary,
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
      const SettingsScreen(),
    ];

    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Opacity(
              opacity: selectedIndex == 0 ? 1.0 : 0.5,
              child: Image.asset(
                'assets/images/icon/home_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Opacity(
              opacity: selectedIndex == 1 ? 1.0 : 0.5,
              child: Image.asset(
                'assets/images/icon/calendar_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Opacity(
              opacity: selectedIndex == 2 ? 1.0 : 0.5,
              child: Image.asset(
                'assets/images/icon/analytics_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
            label: 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: Opacity(
              opacity: selectedIndex == 3 ? 1.0 : 0.5,
              child: Image.asset(
                'assets/images/icon/setting_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
            ),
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

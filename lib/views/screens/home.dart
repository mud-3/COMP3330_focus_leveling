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
  // Record Manual Session Modal
  // -----------------------------------------------------------------
  void _showRecordSessionModal(BuildContext context) async {
    final userVM = context.read<UserViewModel>();
    final sessionVM = context.read<SessionViewModel>();

    final titleController = TextEditingController();
    int difficulty = 2; // 1-3 similar to tasks
    DateTime? startTime = DateTime.now().subtract(const Duration(hours: 1));
    DateTime? endTime = DateTime.now();

    Future<void> pickDateTime({
      required bool isStart,
      required void Function(StateSetter, DateTime) onPicked,
      required StateSetter setModalState,
    }) async {
      final initial = isStart ? (startTime ?? DateTime.now()) : (endTime ?? DateTime.now());
      final date = await showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (date == null) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initial),
      );
      if (time == null) return;
      final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      onPicked(setModalState, combined);
    }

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
                left: 20,
                right: 20,
                top: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Text(
                      'Record Past Session',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Quest / Session name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Difficulty'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text('Easy'),
                        Text('Normal'),
                        Text('Hard'),
                      ],
                    ),
                    Slider(
                      value: difficulty.toDouble(),
                      min: 1,
                      max: 3,
                      divisions: 2,
                      label: difficulty == 1
                          ? 'Easy'
                          : (difficulty == 2 ? 'Normal' : 'Hard'),
                      onChanged: (val) {
                        setModalState(() => difficulty = val.round());
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Start Time'),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            startTime != null
                                ? '${startTime!.year}-${startTime!.month.toString().padLeft(2, '0')}-${startTime!.day.toString().padLeft(2, '0')} '
                                  '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}'
                                : 'Not set',
                          ),
                        ),
                        TextButton(
                          onPressed: () => pickDateTime(
                            isStart: true,
                            setModalState: setModalState,
                            onPicked: (s, dt) {
                              s(() => startTime = dt);
                            },
                          ),
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('End Time'),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            endTime != null
                                ? '${endTime!.year}-${endTime!.month.toString().padLeft(2, '0')}-${endTime!.day.toString().padLeft(2, '0')} '
                                  '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}'
                                : 'Not set',
                          ),
                        ),
                        TextButton(
                          onPressed: () => pickDateTime(
                            isStart: false,
                            setModalState: setModalState,
                            onPicked: (s, dt) {
                              s(() => endTime = dt);
                            },
                          ),
                          child: const Text('Pick'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (titleController.text.trim().isEmpty ||
                                  startTime == null ||
                                  endTime == null ||
                                  endTime!.isBefore(startTime!)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please fill all fields and ensure end time is after start time.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }

                              // 1) Persist session via SessionViewModel/SessionRepository
                              final sessionId = await sessionVM.recordManualSession(
                                subject: titleController.text.trim(),
                                startTime: startTime!,
                                endTime: endTime!,
                              );

                              // 2) Apply XP/health/totalHours via UserViewModel/UserRepository
                              await userVM.completeTaskFromSession(
                                sessionId: sessionId,
                                difficulty: difficulty,
                                onTime: true,
                              );

                              if (!mounted) return;
                              Navigator.pop(context);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Session recorded! XP and calendar updated.'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            },
                            icon: const Icon(Icons.save),
                            label: const Text('Save Session'),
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
                          onPressed: () => _showAddTaskModal(context, todoVM),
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

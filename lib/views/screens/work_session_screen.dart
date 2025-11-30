/// Work Session Screen
///
/// The main work/study timer screen where users track their focus sessions.
/// Features a stopwatch, task selection, and energy level management.
///
/// **Features**:
/// - Task selection from prioritized list
/// - Stopwatch timer with start/pause/resume/stop
/// - Energy level selection (Low/Medium/High difficulty)
/// - Random background wallpaper from assets
/// - Real-time XP and health tracking
/// - Session persistence and history
/// - Developer button (adds 10 minutes for testing)
///
/// **Flow**:
/// 1. User selects a task (or navigates with pre-selected task)
/// 2. User selects energy level (determines difficulty/XP multiplier)
/// 3. Timer starts automatically
/// 4. User can pause/resume during session
/// 5. User clicks stop to end session
/// 6. XP is awarded based on: difficulty × duration ÷ 10
/// 7. Category mastery increases
/// 8. Session saved to calendar
///
/// **Interactions**:
/// - Tap task card: Select task for session
/// - Tap energy level: Set session difficulty
/// - Tap "Start": Begin timer
/// - Tap "Pause": Pause timer
/// - Tap "Resume": Continue timer
/// - Tap "Stop": End session and award XP
/// - Tap "Dev +10m": Add 10 minutes (testing only)
///
/// **State Management**:
/// - SessionViewModel: Timer and session state
/// - UserViewModel: XP and health updates
/// - TodoListViewModel: Task list and completion
///
/// **XP Calculation**:
/// - Formula: difficulty × duration_minutes ÷ 10
/// - Example: Difficulty 2, 60 minutes = 12 XP
///
/// **Energy Levels**:
/// - Low: Difficulty 1 (easy tasks, less XP)
/// - Medium: Difficulty 2 (normal tasks, normal XP)
/// - High: Difficulty 3 (hard tasks, more XP)
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focus_leveling/data/models/todo.dart';
import 'package:focus_leveling/viewmodels/session_viewmodel.dart';
import 'package:focus_leveling/viewmodels/task_viewmodel.dart';
import 'package:focus_leveling/viewmodels/user_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_card.dart';

enum EnergyLevel { low, medium, high }

class WorkSessionScreen extends StatefulWidget {
  final Todo? task;
  const WorkSessionScreen({super.key, this.task});

  @override
  State<WorkSessionScreen> createState() => _WorkSessionScreenState();
}

class _WorkSessionScreenState extends State<WorkSessionScreen> {
  EnergyLevel? _selectedEnergy;
  List<Todo> _sortedTasks = [];
  Todo? _selectedTask;
  Timer? _timer;
  late String _backgroundImage;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    // Select random background
    final random = Random();
    final bgNumber = random.nextInt(8) + 1; // 1 to 8
    _backgroundImage =
        'assets/images/background/workscreen_background$bgNumber.png';

    // Initialize with passed task if any
    if (widget.task != null) {
      _selectedTask = widget.task;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final sessionVM = context.read<SessionViewModel>();
        if (!sessionVM.isRunning) {
          _startWorkSession(widget.task!, sessionVM);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final taskVM = context.read<TodoListViewModel>();
    await taskVM.loadTodos();
    setState(() {
      _sortedTasks = taskVM.todos.where((t) => !t.completed).toList();
    });
  }

  List<Todo> _getFilteredTasks() {
    if (_selectedEnergy == null) return [];

    final tasks = List<Todo>.from(_sortedTasks);

    if (_selectedEnergy == EnergyLevel.low) {
      // Low energy: Easiest first (Difficulty ASC), then shortest time (Time ASC)
      tasks.sort((a, b) {
        // 1. Deadline Priority
        if (a.deadline != null && b.deadline != null) {
          final deadlineCompare = a.deadline!.compareTo(b.deadline!);
          if (deadlineCompare != 0) return deadlineCompare;
        } else if (a.deadline != null) {
          return -1; // a has deadline, comes first
        } else if (b.deadline != null) {
          return 1; // b has deadline, comes first
        }

        // 2. Energy Logic
        final diffCompare = a.difficulty.compareTo(b.difficulty);
        if (diffCompare != 0) return diffCompare;
        return a.estimatedTime.compareTo(b.estimatedTime);
      });
    } else if (_selectedEnergy == EnergyLevel.high) {
      // High energy: Hardest first (Difficulty DESC), then shortest time (Time ASC)
      tasks.sort((a, b) {
        // 1. Deadline Priority
        if (a.deadline != null && b.deadline != null) {
          final deadlineCompare = a.deadline!.compareTo(b.deadline!);
          if (deadlineCompare != 0) return deadlineCompare;
        } else if (a.deadline != null) {
          return -1; // a has deadline, comes first
        } else if (b.deadline != null) {
          return 1; // b has deadline, comes first
        }

        // 2. Energy Logic
        final diffCompare = b.difficulty.compareTo(a.difficulty);
        if (diffCompare != 0) return diffCompare;
        return a.estimatedTime.compareTo(b.estimatedTime);
      });
    } else {
      // Medium energy: Shortest time first (Time ASC), then easiest (Difficulty ASC)
      tasks.sort((a, b) {
        // 1. Deadline Priority
        if (a.deadline != null && b.deadline != null) {
          final deadlineCompare = a.deadline!.compareTo(b.deadline!);
          if (deadlineCompare != 0) return deadlineCompare;
        } else if (a.deadline != null) {
          return -1; // a has deadline, comes first
        } else if (b.deadline != null) {
          return 1; // b has deadline, comes first
        }

        // 2. Energy Logic
        final timeCompare = a.estimatedTime.compareTo(b.estimatedTime);
        if (timeCompare != 0) return timeCompare;
        return a.difficulty.compareTo(b.difficulty);
      });
    }

    return tasks;
  }

  void _startTimer(SessionViewModel sessionVM) {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      sessionVM.updateElapsedTime();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  Future<void> _startWorkSession(Todo task, SessionViewModel sessionVM) async {
    await sessionVM.startSession(
      todoId: task.id!,
      categoryId: task.categoryId ?? 1, // Default to 1 if null
    );

    // Start Health Decay
    if (mounted) {
      context.read<UserViewModel>().startWorkLoop(task.difficulty);
    }

    setState(() {
      _selectedTask = task;
    });
    _startTimer(sessionVM);
  }

  Future<void> _stopWorkSession(
    SessionViewModel sessionVM,
    TodoListViewModel taskVM,
  ) async {
    _stopTimer();

    // Start Health Regen
    if (mounted) {
      context.read<UserViewModel>().startRegenLoop();
    }

    if (_selectedTask == null) return;

    final userVM = context.read<UserViewModel>();

    // 1) End the live session and get the completed session (with id/duration/xp_earned)
    final completedSession = await sessionVM.stopSession(
      _selectedTask!.difficulty,
    );

    // 2) Apply XP/health/totalHours based on this completed session, without re-ending it
    await userVM.completeTaskFromSession(
      sessionId: completedSession.id!,
      difficulty: _selectedTask!.difficulty,
      onTime: true,
      endedSession: completedSession,
    );

    if (!mounted) return;

    // Ask if task is completed
    final isCompleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Task Completed?'),
        content: const Text('Have you completed this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not Yet'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Completed!'),
          ),
        ],
      ),
    );

    if (isCompleted == true) {
      // Mark task as completed
      await taskVM.completeTodo(_selectedTask!);
      if (!mounted) return;
      Navigator.pop(context);
    } else {
      // Update task with new estimates
      if (!mounted) return;
      _showUpdateTaskDialog(taskVM);
    }
  }

  void _showUpdateTaskDialog(TodoListViewModel taskVM) {
    int newDifficulty = _selectedTask!.difficulty;
    int newEstimatedTime = (_selectedTask!.estimatedTime / 30).ceil().clamp(
      1,
      3,
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Update Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Difficulty Slider
              const Text('Difficulty (1-3)'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [Text('Easy'), Text('Normal'), Text('Hard')],
              ),
              Slider(
                value: newDifficulty.toDouble(),
                min: 1,
                max: 3,
                divisions: 2,
                label: newDifficulty == 1
                    ? 'Easy'
                    : (newDifficulty == 2 ? 'Normal' : 'Hard'),
                onChanged: (val) {
                  setState(() => newDifficulty = val.round());
                },
                activeColor: NeoTheme.primary,
                inactiveColor: Colors.grey[300],
                thumbColor: Colors.black,
              ),
              const SizedBox(height: 16),
              // Estimated Time Slider
              const Text('Estimated Time'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [Text('Short'), Text('Normal'), Text('Long')],
              ),
              Slider(
                value: newEstimatedTime.toDouble(),
                min: 1,
                max: 3,
                divisions: 2,
                label: newEstimatedTime == 1
                    ? 'Short'
                    : (newEstimatedTime == 2 ? 'Normal' : 'Long'),
                onChanged: (val) {
                  setState(() => newEstimatedTime = val.round());
                },
                activeColor: NeoTheme.primary,
                inactiveColor: Colors.grey[300],
                thumbColor: Colors.black,
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await taskVM.updateTodo(
                  id: _selectedTask!.id!,
                  difficulty: newDifficulty,
                  estimatedTime:
                      newEstimatedTime * 30, // Convert back to minutes
                );

                if (!mounted) return;
                Navigator.pop(context);
              },
              child: const Text('Update & Return'),
            ),
          ],
        ),
      ),
    );
  }

  void _addDevTenMinutes(SessionViewModel sessionVM) {
    // Bump the current session's start time by 10 minutes backward (dev/testing only).
    sessionVM.devAddTimeToCurrentSession(const Duration(minutes: 10));

    // Decrease health by 5 for using dev cheat
    context.read<UserViewModel>().decreaseHealth(5);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('+10 minutes added to session (dev only)'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionVM = Provider.of<SessionViewModel>(context);
    final taskVM = Provider.of<TodoListViewModel>(context);
    final userVM = Provider.of<UserViewModel>(context);

    // Check for low health auto-pause
    if (sessionVM.isRunning && (userVM.user?.health ?? 100) <= 10) {
      // Use addPostFrameCallback to avoid state changes during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        sessionVM.pauseSession();
        _stopTimer();
        userVM.startRegenLoop(); // Switch to regen
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('⚠️ Health Critical!'),
            content: const Text(
              'Your health has dropped to 10 or below. The session has been paused automatically. Please take a break!',
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK, I will rest'),
              ),
            ],
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        title: const Text(
          'Start Leveling Up',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: NeoTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _selectedTask == null
          ? _buildTaskSelectionView(sessionVM)
          : Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(_backgroundImage),
                  fit: BoxFit.cover,
                  opacity: 0.3,
                ),
              ),
              child: _buildWorkingView(sessionVM, taskVM, userVM),
            ),
    );
  }

  // ... (skipping unchanged parts)

  Widget _buildTaskSelectionView(SessionViewModel sessionVM) {
    if (_selectedEnergy == null) {
      return _buildEnergySelection();
    }

    final filteredTasks = _getFilteredTasks();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Energy Level: ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: NeoTheme.white,
                      border: NeoTheme.neoBorder,
                      borderRadius: NeoTheme.neoRadius,
                      boxShadow: NeoTheme.neoShadow,
                    ),
                    child: Text(
                      _selectedEnergy!.name.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              NeoButton(
                onPressed: () => setState(() => _selectedEnergy = null),
                label: 'Change',
                color: NeoTheme.white,
                textColor: Colors.black,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return NeoCard(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: EdgeInsets.zero,
                onTap: () => _startWorkSession(task, sessionVM),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    task.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.categoryName != null)
                        Text('Category: ${task.categoryName}'),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ...List.generate(
                            task.difficulty,
                            (i) => const Icon(
                              Icons.bolt,
                              size: 16,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 4),
                          ...List.generate(
                            (task.estimatedTime / 30).ceil().clamp(1, 3),
                            (i) => const Text(
                              '🕒',
                              style: TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                      if (task.deadline != null)
                        Text(
                          'Deadline: ${task.deadline!.toLocal().toString().split(' ')[0]}',
                          style: const TextStyle(
                            color: NeoTheme.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward,
                    color: Colors.black,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEnergySelection() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'How is your energy level right now?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          _energyButton('Low Energy', '🔋', EnergyLevel.low, Colors.orange),
          const SizedBox(height: 16),
          _energyButton('Medium Energy', '⚡', EnergyLevel.medium, Colors.blue),
          const SizedBox(height: 16),
          _energyButton('High Energy', '🔥', EnergyLevel.high, Colors.green),
        ],
      ),
    );
  }

  Widget _energyButton(
    String label,
    String emoji,
    EnergyLevel level,
    Color color,
  ) {
    return NeoButton(
      onPressed: () => setState(() => _selectedEnergy = level),
      label: '$emoji $label',
      color: color,
      textColor: Colors.black,
    );
  }

  Widget _buildWorkingView(
    SessionViewModel sessionVM,
    TodoListViewModel taskVM,
    UserViewModel userVM,
  ) {
    final elapsed = sessionVM.elapsedTime;
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes % 60;
    final seconds = elapsed.inSeconds % 60;
    final health = userVM.user?.health ?? 100;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _selectedTask!.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            if (_selectedTask!.categoryName != null)
              Text(
                'Category: ${_selectedTask!.categoryName}',
                style: const TextStyle(fontSize: 16),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(
                  (_selectedTask!.estimatedTime / 30).ceil().clamp(1, 3),
                  (i) => const Text('🕒', style: TextStyle(fontSize: 20)),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Health Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.favorite, color: NeoTheme.accent),
                const SizedBox(width: 8),
                Text(
                  'HP: $health/100',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: NeoTheme.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 200,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: NeoTheme.neoRadius,
                  border: NeoTheme.neoBorder,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                    value: health / 100,
                    backgroundColor: NeoTheme.accent.withValues(alpha: .2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                    minHeight: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w900,
                color: NeoTheme.text,
                fontFamily: 'Courier',
              ),
            ),
            const SizedBox(height: 16),
            // Developer-only button to add 10 minutes
            if (sessionVM.isRunning)
              NeoButton(
                onPressed: () => _addDevTenMinutes(sessionVM),
                icon: Icons.build_circle,
                label: 'Dev +10m',
                color: Colors.grey[300],
                textColor: Colors.grey[800],
              ),
            const SizedBox(height: 32),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                if (sessionVM.isRunning)
                  NeoButton(
                    onPressed: () {
                      sessionVM.pauseSession();
                      _stopTimer();
                      userVM.startRegenLoop();
                    },
                    icon: Icons.pause,
                    label: 'Pause',
                    color: NeoTheme.white,
                    textColor: Colors.black,
                  ),
                if (sessionVM.isPaused)
                  NeoButton(
                    onPressed: () {
                      sessionVM.resumeSession();
                      _startTimer(sessionVM);
                      userVM.startWorkLoop(_selectedTask!.difficulty);
                    },
                    icon: Icons.play_arrow,
                    label: 'Resume',
                    color: NeoTheme.secondary,
                  ),
                NeoButton(
                  onPressed: () => _stopWorkSession(sessionVM, taskVM),
                  icon: Icons.stop,
                  label: 'Stop',
                  color: NeoTheme.accent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

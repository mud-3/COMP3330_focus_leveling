import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:focus_leveling/data/models/todo.dart';
import 'package:focus_leveling/viewmodels/session_viewmodel.dart';
import 'package:focus_leveling/viewmodels/task_viewmodel.dart';
import 'package:focus_leveling/viewmodels/user_viewmodel.dart';

enum EnergyLevel { low, medium, high }

class WorkSessionScreen extends StatefulWidget {
  const WorkSessionScreen({Key? key}) : super(key: key);

  @override
  State<WorkSessionScreen> createState() => _WorkSessionScreenState();
}

class _WorkSessionScreenState extends State<WorkSessionScreen> {
  EnergyLevel? _selectedEnergy;
  List<Todo> _sortedTasks = [];
  Todo? _selectedTask;
  Timer? _timer;
  late final String _randomBackground;
  @override
  void initState() {
    super.initState();
    _randomBackground = _getRandomBackground();
    _loadTasks();
  }
  String _getRandomBackground() {
    final random = Random();
    final index = random.nextInt(5) + 1; // 1 to 5
    return 'assets/images/background/workscreen_background$index.png';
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
      tasks.sort((a, b) {
        final scoreA = a.difficulty + (a.estimatedTime / 60);
        final scoreB = b.difficulty + (b.estimatedTime / 60);
        return scoreA.compareTo(scoreB);
      });
    } else if (_selectedEnergy == EnergyLevel.high) {
      tasks.sort((a, b) {
        final timeCompare = a.estimatedTime.compareTo(b.estimatedTime);
        if (timeCompare != 0) return timeCompare;
        return b.difficulty.compareTo(a.difficulty);
      });
    } else {
      tasks.sort((a, b) => a.estimatedTime.compareTo(b.estimatedTime));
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
      subject: task.subject ?? 'General',
    );
    setState(() {
      _selectedTask = task;
    });
    _startTimer(sessionVM);
  }

  Future<void> _stopWorkSession(SessionViewModel sessionVM, TodoListViewModel taskVM) async {
    _stopTimer();

    if (_selectedTask == null) return;

    final userVM = context.read<UserViewModel>();
    final completedSession = await sessionVM.stopSession(_selectedTask!.difficulty);

    await userVM.completeTaskFromSession(
      sessionId: completedSession.id!,
      difficulty: _selectedTask!.difficulty,
      onTime: true,
      endedSession: completedSession,
    );

    if (!mounted) return;

    final isCompleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Task Completed?'),
        content: const Text('Have you completed this task?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Not Yet')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes, Completed!')),
        ],
      ),
    );

    if (isCompleted == true) {
      await taskVM.completeTodo(_selectedTask!);
      if (!mounted) return;
      Navigator.pop(context);
    } else {
      if (!mounted) return;
      _showUpdateTaskDialog(taskVM);
    }
  }

  void _showUpdateTaskDialog(TodoListViewModel taskVM) {
    final difficultyController = TextEditingController(text: _selectedTask!.difficulty.toString());
    final timeController = TextEditingController(text: _selectedTask!.estimatedTime.toString());

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Update Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: difficultyController, decoration: const InputDecoration(labelText: 'New Difficulty (1-5)'), keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            TextField(controller: timeController, decoration: const InputDecoration(labelText: 'Estimated Time Left (minutes)'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              final newDiff = int.tryParse(difficultyController.text) ?? _selectedTask!.difficulty;
              final newTime = int.tryParse(timeController.text) ?? _selectedTask!.estimatedTime;
              await taskVM.updateTodo(id: _selectedTask!.id!, difficulty: newDiff, estimatedTime: newTime);
              if (!mounted) return;
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Update & Return'),
          ),
        ],
      ),
    );
  }

  void _addDevTenMinutes(SessionViewModel sessionVM) {
    sessionVM.devAddTimeToCurrentSession(const Duration(minutes: 10));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('+10 minutes added (dev only)'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionVM = Provider.of<SessionViewModel>(context);
    final taskVM   = Provider.of<TodoListViewModel>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Start Leveling Up'),
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
      ),

      // --------------------------------------------------------------
      //  STACK: 1. Background image   2. Your UI
      // --------------------------------------------------------------
      body: Stack(
        children: [
          // ---- 1. FULL-SCREEN BACKGROUND (lowest layer) ----
          Positioned.fill(
            child: Image.asset(
              _randomBackground,
              fit: BoxFit.cover,
            ),
          ),

          // ---- 2. DARK OVERLAY (so text stays readable) ----
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.45)),
          ),

          // ---- 3. YOUR ORIGINAL UI (on top of everything) ----
          _selectedTask == null
              ? _buildTaskSelectionView(sessionVM)
              : _buildWorkingView(sessionVM, taskVM),
        ],
      ),
    );
  }

  // Rest of your methods remain exactly the same...
  // (Energy selection, task list, timer view, etc.)
  // Just copy-paste the rest from your original file below:

  Widget _buildTaskSelectionView(SessionViewModel sessionVM) {
    if (_selectedEnergy == null) {
      return _buildEnergySelection();
    }

    final filteredTasks = _getFilteredTasks();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              const Text('Energy Level: ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              Chip(label: Text(_selectedEnergy!.name.toUpperCase(), style: const TextStyle(color: Colors.white)), backgroundColor: Colors.white.withOpacity(0.3)),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _selectedEnergy = null),
                child: const Text('Change', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return Card(
                color: Colors.white.withOpacity(0.9),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.subject != null) Text('Subject: ${task.subject}'),
                      Row(
                        children: [
                          ...List.generate(task.difficulty, (i) => const Icon(Icons.bolt, size: 16, color: Colors.amber)),
                          const SizedBox(width: 8),
                          const Icon(Icons.access_time, size: 16),
                          Text(' ${task.estimatedTime} min'),
                        ],
                      ),
                      if (task.deadline != null)
                        Text('Deadline: ${task.deadline!.toLocal().toString().split(' ')[0]}',
                            style: const TextStyle(color: Colors.red, fontSize: 12)),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward, color: Colors.blue),
                  onTap: () => _startWorkSession(task, sessionVM),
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
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          _energyButton('Low Energy', 'Low Battery', EnergyLevel.low, Colors.orange),
          const SizedBox(height: 20),
          _energyButton('Medium Energy', 'Lightning', EnergyLevel.medium, Colors.blue),
          const SizedBox(height: 20),
          _energyButton('High Energy', 'Fire', EnergyLevel.high, Colors.red),
        ],
      ),
    );
  }

  Widget _energyButton(String label, String emoji, EnergyLevel level, Color color) {
    return ElevatedButton(
      onPressed: () => setState(() => _selectedEnergy = level),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.9),
        minimumSize: const Size(280, 70),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 10,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildWorkingView(SessionViewModel sessionVM, TodoListViewModel taskVM) {
    final elapsed = sessionVM.elapsedTime;
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes % 60;
    final seconds = elapsed.inSeconds % 60;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20)],
              ),
              child: Column(
                children: [
                  Text(
                    _selectedTask!.title,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (_selectedTask!.subject != null)
                    Text('Subject: ${_selectedTask!.subject}', style: const TextStyle(fontSize: 18, color: Colors.black54)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ...List.generate(_selectedTask!.difficulty, (i) => const Icon(Icons.bolt, size: 24, color: Colors.amber)),
                      const SizedBox(width: 16),
                      const Icon(Icons.access_time, size: 24),
                      Text(' ${_selectedTask!.estimatedTime} min', style: const TextStyle(fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Text(
                    '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 80, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (sessionVM.isRunning)
                        ElevatedButton.icon(
                          onPressed: () { sessionVM.pauseSession(); _stopTimer(); },
                          icon: const Icon(Icons.pause, size: 28),
                          label: const Text('Pause', style: TextStyle(fontSize: 18)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: const Size(140, 60)),
                        ),
                      if (sessionVM.isPaused)
                        ElevatedButton.icon(
                          onPressed: () { sessionVM.resumeSession(); _startTimer(sessionVM); },
                          icon: const Icon(Icons.play_arrow, size: 28),
                          label: const Text('Resume', style: TextStyle(fontSize: 18)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(140, 60)),
                        ),
                      const SizedBox(width: 20),
                      ElevatedButton.icon(
                        onPressed: () => _stopWorkSession(sessionVM, taskVM),
                        icon: const Icon(Icons.stop, size: 28),
                        label: const Text('Stop', style: TextStyle(fontSize: 18)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size(140, 60)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
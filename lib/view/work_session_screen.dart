import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/task_viewmodel.dart';
import '../data/local/model/todo.dart';

class WorkSessionScreen extends StatefulWidget {
  const WorkSessionScreen({super.key});

  @override
  State<WorkSessionScreen> createState() => _WorkSessionScreenState();
}

class _WorkSessionScreenState extends State<WorkSessionScreen> {
  int? availableMinutes;
  Todo? selectedTask;
  int secondsLeft = 0;
  Timer? timer;
  bool isWorking = false;

  final TextEditingController _timeInput = TextEditingController();

  void _selectTask(TodoListViewModel vm) {
    if (availableMinutes == null) return;

    final candidates = vm.todos
        .where((t) => !t.completed && t.estimatedTime <= availableMinutes!)
        .toList();

    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No suitable task found!')),
      );
      return;
    }

    candidates.sort((a, b) => b.priority.compareTo(a.priority));
    candidates.sort((b, a) => b.estimatedTime.compareTo(a.estimatedTime));
    setState(() {
      selectedTask = candidates.first;
      secondsLeft = selectedTask!.estimatedTime * 60;
    });
  }

  void _startTimer(TodoListViewModel vm) {
    if (selectedTask == null) return;

    setState(() => isWorking = true);

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft > 0) {
        setState(() => secondsLeft--);
      } else {
        t.cancel();
        setState(() => isWorking = false);
        vm.toggleTodo(selectedTask!);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Completed "${selectedTask!.title}"')),
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _timeInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TodoListViewModel(),
      child: Consumer<TodoListViewModel>(
        builder: (context, vm, _) => Scaffold(
          appBar: AppBar(title: const Text('Smart Work Session')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (!isWorking && selectedTask == null) ...[
                  const Text(
                    'How long do you want to work? (minutes)',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _timeInput,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Enter time in minutes',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      final val = int.tryParse(_timeInput.text);
                      if (val != null && val > 0) {
                        setState(() => availableMinutes = val);
                        _selectTask(vm);
                      }
                    },
                    child: const Text('Find Task'),
                  ),
                ] else if (!isWorking && selectedTask != null) ...[
                  Text(
                    'Next Task:',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${selectedTask!.title}\nPriority: ${selectedTask!.priority} | Est: ${selectedTask!.estimatedTime} min',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Start Working'),
                    onPressed: () => _startTimer(vm),
                  ),
                ] else if (isWorking) ...[
                  Text(
                    selectedTask!.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '${(secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(secondsLeft % 60).toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: 1 - (secondsLeft / (selectedTask!.estimatedTime * 60)),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.stop),
                    label: const Text('Cancel'),
                    onPressed: () {
                      timer?.cancel();
                      setState(() {
                        isWorking = false;
                        selectedTask = null;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/task_viewmodel.dart';

class AddTaskBottomSheet extends StatefulWidget {
  const AddTaskBottomSheet({super.key});

  @override
  State<AddTaskBottomSheet> createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  int _difficulty = 2;
  int _estimatedTime = 2;
  String? _subject;
  DateTime? _deadline;

  final List<String> _subjects = [
    'Work', 'Personal', 'Sports', 'Health', 'Study', 'Travel', 'relaxation', 'Other'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              controller: _titleController,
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
              children: const [
                Text('Easy'),
                Text('Normal'),
                Text('Hard'),
              ],
            ),
            Slider(
              value: _difficulty.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              label: _difficulty == 1 ? 'Easy' : (_difficulty == 2 ? 'Normal' : 'Hard'),
              onChanged: (val) {
                setState(() => _difficulty = val.round());
              },
            ),
            const SizedBox(height: 16),
            // Estimated Time Slider
            const Text('Estimated Time'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Short'),
                Text('Normal'),
                Text('Long'),
              ],
            ),
            Slider(
              value: _estimatedTime.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              label: _estimatedTime == 1 ? 'Short' : (_estimatedTime == 2 ? 'Normal' : 'Long'),
              onChanged: (val) {
                setState(() => _estimatedTime = val.round());
              },
            ),
            const SizedBox(height: 16),
            // Subject
            const Text('Subject'),
            Wrap(
              spacing: 8,
              children: _subjects.map((s) => ChoiceChip(
                label: Text(s),
                selected: _subject == s,
                onSelected: (selected) {
                  setState(() => _subject = s);
                },
              )).toList(),
            ),
            const SizedBox(height: 16),
            // Deadline
            Row(
              children: [
                const Text('Deadline: '),
                Text(_deadline != null
                    ? '${_deadline!.year}-${_deadline!.month.toString().padLeft(2, '0')}-${_deadline!.day.toString().padLeft(2, '0')}'
                    : 'None'),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _deadline ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _deadline = picked);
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
                      if (_titleController.text.isEmpty) return;
                      
                      await context.read<TodoListViewModel>().addTodo(
                        title: _titleController.text,
                        difficulty: _difficulty,
                        estimatedTime: _estimatedTime,
                        subject: _subject,
                        deadline: _deadline,
                      );
                      if (mounted) Navigator.pop(context);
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
  }
}

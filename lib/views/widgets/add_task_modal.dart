import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/task_viewmodel.dart';

class AddTaskModal extends StatefulWidget {
  const AddTaskModal({Key? key}) : super(key: key);

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal> {
  int difficulty = 2;
  int estimatedTime = 2;
  String? subject;
  DateTime? deadline;
  final List<String> subjects = [
    'Work',
    'Personal',
    'Sports',
    'Health',
    'Study',
    'Travel',
    'relaxation',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<TodoListViewModel>();
    final titleController = viewModel.titleController;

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
              'Add New Task',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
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
              children: const [Text('Easy'), Text('Normal'), Text('Hard')],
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
                setState(() => difficulty = val.round());
              },
            ),
            const SizedBox(height: 16),
            // Estimated Time Slider
            const Text('Estimated Time'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [Text('Short'), Text('Normal'), Text('Long')],
            ),
            Slider(
              value: estimatedTime.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              label: estimatedTime == 1
                  ? 'Short'
                  : (estimatedTime == 2 ? 'Normal' : 'Long'),
              onChanged: (val) {
                setState(() => estimatedTime = val.round());
              },
            ),
            const SizedBox(height: 16),
            // Subject
            const Text('Subject'),
            Wrap(
              spacing: 8,
              children: subjects
                  .map(
                    (s) => ChoiceChip(
                      label: Text(s),
                      selected: subject == s,
                      onSelected: (selected) {
                        setState(() => subject = s);
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            // Deadline
            Row(
              children: [
                const Text('Deadline: '),
                Text(
                  deadline != null
                      ? '${deadline!.year}-${deadline!.month.toString().padLeft(2, '0')}-${deadline!.day.toString().padLeft(2, '0')}'
                      : 'None',
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: deadline ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => deadline = picked);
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
                      if (!mounted) return;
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
  }
}

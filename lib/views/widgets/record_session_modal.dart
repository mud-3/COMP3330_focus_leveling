import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../data/models/category.dart';

class RecordSessionModal extends StatefulWidget {
  const RecordSessionModal({Key? key}) : super(key: key);

  @override
  State<RecordSessionModal> createState() => _RecordSessionModalState();
}

class _RecordSessionModalState extends State<RecordSessionModal> {
  int difficulty = 2;
  int? selectedCategoryId;
  DateTime? startTime = DateTime.now().subtract(const Duration(hours: 1));
  DateTime? endTime = DateTime.now();

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> pickDateTime({
    required bool isStart,
    required void Function(DateTime) onPicked,
  }) async {
    final initial = isStart
        ? (startTime ?? DateTime.now())
        : (endTime ?? DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    final combined = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    onPicked(combined);
  }

  @override
  Widget build(BuildContext context) {
    final userVM = context.read<UserViewModel>();
    final sessionVM = context.read<SessionViewModel>();
    final todoVM = context.watch<TodoListViewModel>(); // Watch for categories
    final categories = todoVM.categories;

    // Set default category if not set
    if (selectedCategoryId == null && categories.isNotEmpty) {
      selectedCategoryId = categories.first.id;
    }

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
            // Category Dropdown
            const Text('Category'),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: selectedCategoryId,
              items: categories.map((Category c) {
                return DropdownMenuItem<int>(value: c.id, child: Text(c.name));
              }).toList(),
              onChanged: (val) {
                setState(() => selectedCategoryId = val);
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Difficulty (1-3)'),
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
                    onPicked: (dt) {
                      setState(() => startTime = dt);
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
                    onPicked: (dt) {
                      setState(() => endTime = dt);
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
                      if (selectedCategoryId == null ||
                          startTime == null ||
                          endTime == null ||
                          endTime!.isBefore(startTime!)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Please fill all fields and ensure end time is after start time.',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      // 1) Persist session via SessionViewModel/SessionRepository
                      final session = await sessionVM.recordManualSession(
                        categoryId: selectedCategoryId!,
                        startTime: startTime!,
                        endTime: endTime!,
                      );

                      // 2) Apply XP/health/totalHours via UserViewModel/UserRepository
                      await userVM.completeTaskFromSession(
                        sessionId: session.id!,
                        difficulty: difficulty,
                        onTime: true,
                        endedSession: session,
                      );
                      if (!mounted) return;
                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Session recorded! XP and calendar updated.',
                          ),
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
  }
}

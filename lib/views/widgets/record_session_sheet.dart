import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../viewmodels/session_viewmodel.dart';
import '../../../viewmodels/user_viewmodel.dart';
import 'package:focus_leveling/views/constants/colors.dart';

class RecordSessionBottomSheet extends StatefulWidget {
  const RecordSessionBottomSheet({super.key});

  @override
  State<RecordSessionBottomSheet> createState() => _RecordSessionBottomSheetState();
}

class _RecordSessionBottomSheetState extends State<RecordSessionBottomSheet> {
  final TextEditingController _titleController = TextEditingController();
  int _difficulty = 2; // 1-3 similar to tasks
  DateTime? _startTime = DateTime.now().subtract(const Duration(hours: 1));
  DateTime? _endTime = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({
    required bool isStart,
    required void Function(DateTime) onPicked,
  }) async {
    final initial = isStart ? (_startTime ?? DateTime.now()) : (_endTime ?? DateTime.now());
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
    
    final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    onPicked(combined);
  }

  @override
  Widget build(BuildContext context) {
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
              controller: _titleController,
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
              value: _difficulty.toDouble(),
              min: 1,
              max: 3,
              divisions: 2,
              label: _difficulty == 1
                  ? 'Easy'
                  : (_difficulty == 2 ? 'Normal' : 'Hard'),
              onChanged: (val) {
                setState(() => _difficulty = val.round());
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
                    _startTime != null
                        ? '${_startTime!.year}-${_startTime!.month.toString().padLeft(2, '0')}-${_startTime!.day.toString().padLeft(2, '0')} '
                          '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}'
                        : 'Not set',
                  ),
                ),
                TextButton(
                  onPressed: () => _pickDateTime(
                    isStart: true,
                    onPicked: (dt) {
                      setState(() => _startTime = dt);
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
                    _endTime != null
                        ? '${_endTime!.year}-${_endTime!.month.toString().padLeft(2, '0')}-${_endTime!.day.toString().padLeft(2, '0')} '
                          '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}'
                        : 'Not set',
                  ),
                ),
                TextButton(
                  onPressed: () => _pickDateTime(
                    isStart: false,
                    onPicked: (dt) {
                      setState(() => _endTime = dt);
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
                      if (_titleController.text.trim().isEmpty ||
                          _startTime == null ||
                          _endTime == null ||
                          _endTime!.isBefore(_startTime!)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please fill all fields and ensure end time is after start time.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final sessionVM = context.read<SessionViewModel>();
                      final userVM = context.read<UserViewModel>();

                      // 1) Persist session via SessionViewModel/SessionRepository
                      final sessionId = await sessionVM.recordManualSession(
                        subject: _titleController.text.trim(),
                        startTime: _startTime!,
                        endTime: _endTime!,
                      );

                      // 2) Apply XP/health/totalHours via UserViewModel/UserRepository
                      await userVM.completeTaskFromSession(
                        sessionId: sessionId,
                        difficulty: _difficulty,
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tdBlue,
                      foregroundColor: Colors.white,
                    ),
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

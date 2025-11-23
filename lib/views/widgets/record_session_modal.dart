import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../viewmodels/user_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../data/models/category.dart';

class RecordSessionModal extends StatefulWidget {
  const RecordSessionModal({Key? key}) : super(key: key);

  @override
  State<RecordSessionModal> createState() => _RecordSessionModalState();
}

class _RecordSessionModalState extends State<RecordSessionModal> {
  final _nameController = TextEditingController();
  int difficulty = 2;
  int? selectedCategoryId;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay.now();

  @override
  void initState() {
    super.initState();
    // Default to 1 hour ago
    final now = DateTime.now();
    _selectedDate = now;
    _endTime = TimeOfDay.fromDateTime(now);
    final start = now.subtract(const Duration(hours: 1));
    _startTime = TimeOfDay.fromDateTime(start);

    // Refresh categories when modal opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryViewModel>().loadCategories();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final initial = isStart ? _startTime : _endTime;
    final time = await showTimePicker(context: context, initialTime: initial);
    if (time != null) {
      setState(() {
        if (isStart) {
          _startTime = time;
        } else {
          _endTime = time;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userVM = context.read<UserViewModel>();
    final sessionVM = context.read<SessionViewModel>();
    final categoryVM = context.watch<CategoryViewModel>();
    final categories = categoryVM.categories;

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
            const SizedBox(height: 16),
            // Session Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Session Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a session name';
                }
                return null;
              },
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
            // Date Picker
            const Text('Date'),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _pickDate,
                child: Text(
                  '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Time Pickers Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Start Time'),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _pickTime(true),
                          child: Text(_startTime.format(context)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('End Time'),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _pickTime(false),
                          child: Text(_endTime.format(context)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (_nameController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please enter a session name.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      if (selectedCategoryId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select a category.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final start = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        _selectedDate.day,
                        _startTime.hour,
                        _startTime.minute,
                      );
                      final end = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        _selectedDate.day,
                        _endTime.hour,
                        _endTime.minute,
                      );

                      if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('End time must be after start time.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      // 1) Persist session via SessionViewModel/SessionRepository
                      final session = await sessionVM.recordManualSession(
                        categoryId: selectedCategoryId!,
                        sessionName: _nameController.text,
                        difficulty: difficulty,
                        startTime: start,
                        endTime: end,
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

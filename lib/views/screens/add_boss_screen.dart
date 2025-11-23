import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../constants/colors.dart';

class AddBossScreen extends StatefulWidget {
  const AddBossScreen({Key? key}) : super(key: key);

  @override
  State<AddBossScreen> createState() => _AddBossScreenState();
}

class _AddBossScreenState extends State<AddBossScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  DateTime? _deadline;
  final List<Milestone> _milestones = [];
  final _milestoneController = TextEditingController();
  final Uuid _uuid = const Uuid();

  void _addMilestone() {
    if (_milestoneController.text.isEmpty) return;
    setState(() {
      _milestones.add(
        Milestone(
          id: _uuid.v4(),
          bossId: '', // Will be set in ViewModel
          description: _milestoneController.text,
          orderIndex: _milestones.length,
        ),
      );
      _milestoneController.clear();
    });
  }

  void _removeMilestone(int index) {
    setState(() {
      _milestones.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Summon a Boss'),
        backgroundColor: tdBGColor,
        elevation: 0,
        foregroundColor: tdBlack,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Boss Name',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'e.g., Final Exams, Project Launch',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                hintText: 'Describe the challenge...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text(
                  'Deadline:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _deadline = picked);
                  },
                  child: Text(
                    _deadline == null
                        ? 'Select Date'
                        : '${_deadline!.year}-${_deadline!.month}-${_deadline!.day}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Milestones (Hit Points)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _milestoneController,
                    decoration: const InputDecoration(
                      hintText: 'Add a milestone...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addMilestone(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: tdBlue),
                  onPressed: _addMilestone,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (int i = 0; i < _milestones.length; i++)
                  ListTile(
                    key: ValueKey(_milestones[i].id),
                    title: Text(_milestones[i].description),
                    leading: const Icon(Icons.shield),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: tdRed),
                      onPressed: () => _removeMilestone(i),
                    ),
                  ),
              ],
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (oldIndex < newIndex) {
                    newIndex -= 1;
                  }
                  final item = _milestones.removeAt(oldIndex);
                  _milestones.insert(newIndex, item);
                });
              },
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (_nameController.text.isEmpty) return;

                  await context.read<BossViewModel>().addBoss(
                    name: _nameController.text,
                    description: _descController.text,
                    deadline: _deadline,
                    milestones: _milestones,
                  );

                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: tdBlue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Summon Boss',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

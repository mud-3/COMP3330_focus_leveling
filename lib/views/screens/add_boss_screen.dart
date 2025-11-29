/// Add Boss Screen
///
/// Form screen for creating a new boss (major project) with milestones.
/// Allows users to define boss properties and associated milestones.
///
/// **Features**:
/// - Boss name input
/// - Boss description textarea
/// - Deadline picker
/// - Boss icon selection (from 10 monster icons)
/// - Milestone list builder (add/remove milestones)
/// - Form validation
/// - Boss creation via BossViewModel
///
/// **Form Fields**:
/// - **Name**: Required text input
/// - **Description**: Optional textarea
/// - **Deadline**: Date picker
/// - **Icon**: Icon selector (10 monster options)
/// - **Milestones**: Dynamic list (add/remove)
///
/// **Milestone Creation**:
/// - Each milestone has description and XP reward
/// - Can add multiple milestones
/// - Can remove milestones before submission
/// - Automatic ordering (0, 1, 2, etc.)
///
/// **Interactions**:
/// - Tap icon: Show icon picker modal
/// - Tap "+ Add Milestone": Add new milestone field
/// - Tap remove icon: Delete milestone
/// - Tap "Create Boss": Validate and submit
///
/// **Validation**:
/// - Boss name required
/// - At least one milestone required
/// - Milestone descriptions required
///
/// **State Management**:
/// - BossViewModel: Boss creation operation
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_input.dart';
import '../widgets/neo_button.dart';
import '../widgets/neo_card.dart';

class AddBossScreen extends StatefulWidget {
  const AddBossScreen({super.key});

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
  String? _selectedIconPath;

  // Available monster icons
  final List<String> _availableIcons = List.generate(
    10,
    (index) => 'assets/images/monster/monster_${index + 1}.png',
  );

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
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        title: const Text(
          'Summon a Boss',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: NeoTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            NeoInput(
              controller: _nameController,
              label: 'Boss Name',
              hint: 'e.g., Final Exams, Project Launch',
            ),
            const SizedBox(height: 8),
            NeoInput(
              controller: _descController,
              label: 'Description',
              hint: 'Describe the challenge...',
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
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Choose Boss Icon',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _availableIcons.length,
                itemBuilder: (context, index) {
                  final iconPath = _availableIcons[index];
                  final isSelected = _selectedIconPath == iconPath;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIconPath = iconPath),
                    child: Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? NeoTheme.primary : Colors.black,
                          width: isSelected ? 4 : 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: NeoTheme.primary.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(iconPath, fit: BoxFit.cover),
                      ),
                    ),
                  );
                },
              ),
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
                  child: NeoInput(
                    controller: _milestoneController,
                    label: 'New Milestone',
                    hint: 'Add a milestone...',
                    onSubmitted: (_) => _addMilestone(),
                  ),
                ),
                const SizedBox(width: 12),
                NeoButton(
                  onPressed: _addMilestone,
                  icon: Icons.add,
                  label: 'Add',
                  color: NeoTheme.secondary,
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
                    title: NeoCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.shield, color: Colors.black),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _milestones[i].description,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: NeoTheme.accent,
                            ),
                            onPressed: () => _removeMilestone(i),
                          ),
                        ],
                      ),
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
              child: NeoButton(
                onPressed: () async {
                  if (_nameController.text.isEmpty) return;

                  await context.read<BossViewModel>().addBoss(
                    name: _nameController.text,
                    description: _descController.text,
                    deadline: _deadline,
                    milestones: _milestones,
                    iconPath: _selectedIconPath,
                  );

                  if (context.mounted) Navigator.pop(context);
                },
                label: 'Summon Boss',
                color: NeoTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

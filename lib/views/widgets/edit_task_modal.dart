/// Edit Task Modal Widget
///
/// A bottom sheet modal for editing existing tasks/quests.
/// Pre-fills form fields with current task data.
///
/// **Features**:
/// - Pre-populated fields from existing task
/// - Edit title, difficulty, estimated time
/// - Change category assignment
/// - Modify deadline
/// - Save changes via TodoListViewModel
///
/// **Interactions**:
/// - Form fields pre-filled with task data
/// - Difficulty and time selectors update visually
/// - Save updates the task in database
/// - Cancel closes modal without changes
///
/// **Usage**:
/// ```dart
/// showModalBottomSheet(
///   context: context,
///   builder: (context) => EditTaskModal(quest: task),
/// )
/// ```

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../data/models/category.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../../data/models/todo.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_input.dart';
import '../widgets/neo_button.dart';

class EditTaskModal extends StatefulWidget {
  final Todo todo;

  const EditTaskModal({super.key, required this.todo});

  @override
  State<EditTaskModal> createState() => _EditTaskModalState();
}

class _EditTaskModalState extends State<EditTaskModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _titleController;
  late int difficulty;
  late int estimatedTime;
  int? selectedCategoryId;
  String? selectedBossId;
  DateTime? deadline;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _titleController = TextEditingController(text: widget.todo.title);
    difficulty = widget.todo.difficulty;
    estimatedTime = widget.todo.estimatedTime;
    selectedCategoryId = widget.todo.categoryId;
    selectedBossId = widget.todo.bossId;
    deadline = widget.todo.deadline;

    // Set initial tab based on existing link
    if (selectedBossId != null) {
      _tabController.index = 1;
    } else {
      _tabController.index = 0;
    }

    // Refresh categories and bosses when modal opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryViewModel>().loadCategories();
      context.read<BossViewModel>().loadBosses();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TodoListViewModel>();
    final categoryViewModel = context.watch<CategoryViewModel>();
    final bossViewModel = context.watch<BossViewModel>();
    final categories = categoryViewModel.categories;
    final activeBosses = bossViewModel.activeBosses;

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
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Edit Task',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            NeoInput(
              controller: _titleController,
              label: 'Title',
              hint: 'Task Title',
            ),
            const SizedBox(height: 16),
            // Difficulty Slider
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
              activeColor: NeoTheme.primary,
              inactiveColor: Colors.grey[300],
              thumbColor: Colors.black,
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 16),
            // Type Selection (Category vs Boss)
            TabBar(
              controller: _tabController,
              labelColor: NeoTheme.primary,
              unselectedLabelColor: Colors.black,
              indicatorColor: NeoTheme.primary,
              indicatorWeight: 4,
              tabs: const [
                Tab(text: 'Category'),
                Tab(text: 'Boss Link'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 80,
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Category Dropdown
                  DropdownButtonFormField<int>(
                    initialValue: selectedCategoryId,
                    items: categories.map((Category c) {
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => selectedCategoryId = val);
                    },
                    decoration: InputDecoration(
                      labelText: 'Select Category',
                      filled: true,
                      fillColor: NeoTheme.white,
                      border: OutlineInputBorder(
                        borderRadius: NeoTheme.neoRadius,
                        borderSide: const BorderSide(
                          color: Colors.black,
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: NeoTheme.neoRadius,
                        borderSide: const BorderSide(
                          color: Colors.black,
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: NeoTheme.neoRadius,
                        borderSide: const BorderSide(
                          color: NeoTheme.primary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  // Boss Dropdown
                  activeBosses.isEmpty
                      ? const Center(child: Text('No active bosses found.'))
                      : DropdownButtonFormField<String>(
                          initialValue: selectedBossId,
                          items: activeBosses.map((Boss b) {
                            return DropdownMenuItem<String>(
                              value: b.id,
                              child: Text(b.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() => selectedBossId = val);
                          },
                        ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Deadline
            Row(
              children: [
                const Text(
                  'Deadline: ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  deadline != null
                      ? '${deadline!.year}-${deadline!.month.toString().padLeft(2, '0')}-${deadline!.day.toString().padLeft(2, '0')}'
                      : 'None',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                NeoButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: deadline ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => deadline = picked);
                  },
                  label: 'Pick',
                  color: NeoTheme.secondary,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: NeoButton(
                    onPressed: () async {
                      await viewModel.updateTodo(
                        id: widget.todo.id!,
                        title: _titleController.text,
                        difficulty: difficulty,
                        estimatedTime: estimatedTime,
                        categoryId: _tabController.index == 0
                            ? selectedCategoryId
                            : null,
                        bossId: _tabController.index == 1
                            ? selectedBossId
                            : null,
                        deadline: deadline,
                      );
                      if (!mounted) return;
                      Navigator.pop(context);
                    },
                    label: 'Update Task',
                    color: NeoTheme.primary,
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

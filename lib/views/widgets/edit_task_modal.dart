import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../data/models/category.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../../data/models/todo.dart';

class EditTaskModal extends StatefulWidget {
  final Todo todo;

  const EditTaskModal({Key? key, required this.todo}) : super(key: key);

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
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Edit Task',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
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
            const SizedBox(height: 16),
            // Type Selection (Category vs Boss)
            TabBar(
              controller: _tabController,
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.grey,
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
                    value: selectedCategoryId,
                    items: categories.map((Category c) {
                      return DropdownMenuItem<int>(
                        value: c.id,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => selectedCategoryId = val);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Select Category',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                  // Boss Dropdown
                  activeBosses.isEmpty
                      ? const Center(child: Text('No active bosses found.'))
                      : DropdownButtonFormField<String>(
                          value: selectedBossId,
                          items: activeBosses.map((Boss b) {
                            return DropdownMenuItem<String>(
                              value: b.id,
                              child: Text(b.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() => selectedBossId = val);
                          },
                          decoration: const InputDecoration(
                            labelText: 'Select Boss',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                ],
              ),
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
                    child: const Text('Update Task'),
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

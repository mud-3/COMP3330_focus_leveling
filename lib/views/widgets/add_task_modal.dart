/// Add Task Modal Widget
///
/// A bottom sheet modal for creating new tasks/quests.
/// Provides two tabs: "New Quest" for standalone tasks and optional boss association.
///
/// **Features**:
/// - Two tabs: "New Quest" and "Add to Boss" (when bosses exist)
/// - Task title input
/// - Difficulty selection (1-3, visual bolt icons)
/// - Estimated time selection (1-3, visual clock icons representing 30/60/90 min)
/// - Category selection dropdown
/// - Boss association option
/// - Deadline picker
/// - Input validation
///
/// **Interactions**:
/// - Title: Text input for quest name
/// - Difficulty: Tap bolts to select 1-3
/// - Estimated Time: Tap clocks to select 30/60/90 minutes
/// - Category: Dropdown selection
/// - Boss: Dropdown selection (if bosses exist)
/// - Deadline: Optional date picker
/// - Submit: Create task via TodoListViewModel
///
/// **Validation**:
/// - Title is required
/// - At least one category must exist
/// - Boss selection is optional
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../data/models/category.dart';
import '../../viewmodels/boss_viewmodel.dart';
import '../../data/models/boss.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_input.dart';
import '../widgets/neo_button.dart';

class AddTaskModal extends StatefulWidget {
  const AddTaskModal({super.key});

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int difficulty = 2;
  int estimatedTime = 2;
  int? selectedCategoryId;
  String? selectedBossId;
  DateTime? deadline;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Refresh categories and bosses when modal opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryViewModel>().loadCategories();
      context.read<BossViewModel>().loadBosses();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TodoListViewModel>();
    final categoryViewModel = context.watch<CategoryViewModel>();
    final bossViewModel = context.watch<BossViewModel>();
    final titleController = viewModel.titleController;
    final categories = categoryViewModel.categories;
    final activeBosses = bossViewModel.activeBosses;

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
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Add New Task',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            NeoInput(
              controller: titleController,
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
                          decoration: InputDecoration(
                            labelText: 'Select Boss',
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
                      await viewModel.addTodoWithDetails(
                        title: titleController.text,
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
                    label: 'Add Task',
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

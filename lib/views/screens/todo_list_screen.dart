import 'package:flutter/material.dart';
import 'work_session_screen.dart';
import 'package:provider/provider.dart';
import '/viewmodels/task_viewmodel.dart';
import '/viewmodels/user_viewmodel.dart';

class TodoListScreen extends StatelessWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userVM = Provider.of<UserViewModel>(context, listen: false);
    return ChangeNotifierProvider(
      create: (_) => TodoListViewModel(userViewModel: userVM),
      child: Consumer<TodoListViewModel>(
        builder: (context, vm, child) => Scaffold(
          appBar: AppBar(title: const Text('To-Do List')),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      // --- Task title input ---
                      TextField(
                        controller: vm.titleController,
                        decoration: const InputDecoration(
                          labelText: 'Task title',
                        ),
                      ),
                      const SizedBox(height: 8),

                      // --- Priority input ---
                      DropdownButtonFormField<int>(
                        initialValue: vm.priority,
                        decoration: const InputDecoration(
                          labelText: 'Priority (1–3)',
                        ),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('1 - Low')),
                          DropdownMenuItem(value: 2, child: Text('2 - Medium')),
                          DropdownMenuItem(value: 3, child: Text('3 - High')),
                        ],
                        onChanged: (val) {
                          if (val != null) vm.priority = val;
                        },
                      ),
                      const SizedBox(height: 8),

                      // --- Estimated time input ---
                      TextField(
                        controller: vm.timeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Estimated time (minutes)',
                        ),
                      ),
                      const SizedBox(height: 8),

                      ElevatedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Add Task'),
                        onPressed: vm.addTodo,
                      ),
                    ],
                  ),
                ),

                // --- Task list ---
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: vm.todos.length,
                  itemBuilder: (context, index) {
                    final todo = vm.todos[index];
                    return ListTile(
                      title: Text(
                        '${todo.title} (P${todo.priority}, ${todo.estimatedTime} min)',
                        style: TextStyle(
                          decoration: todo.completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      leading: Checkbox(
                        value: todo.completed,
                        onChanged: (_) => vm.completeTodo(todo),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => vm.deleteTodo(todo.id!),
                      ),
                    );
                  },
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WorkSessionScreen()),
                    );
                  },
                  child: const Text('Start Smart Work Session'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

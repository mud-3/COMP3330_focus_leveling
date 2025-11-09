import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:provider/provider.dart';
import '../data/local/model/todo.dart';
import '../viewmodel/task_viewmodel.dart';

class ProgressCalendarScreen extends StatefulWidget {
  const ProgressCalendarScreen({super.key});

  @override
  State<ProgressCalendarScreen> createState() => _ProgressCalendarScreenState();
}

class _ProgressCalendarScreenState extends State<ProgressCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.week; // 👈 Only week view

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<TodoListViewModel>(context);

    // Group todos by actual completion date
    Map<DateTime, List<Todo>> completedByDate = {};
    for (var todo in vm.todos.where((t) => t.completed)) {
      if (todo.completedDate != null) {
        final day = DateTime(todo.completedDate!.year, todo.completedDate!.month, todo.completedDate!.day);
        completedByDate.putIfAbsent(day, () => []).add(todo);
      }
    }

    List<Todo> getTasksForDay(DateTime day) {
      final key = DateTime(day.year, day.month, day.day);
      return completedByDate[key] ?? [];
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Progress Calendar')),
      body: Column(
        children: [
          TableCalendar<Todo>(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: getTasksForDay,
            calendarFormat: _calendarFormat, // 👈 Week view
            availableCalendarFormats: const {
              CalendarFormat.week: 'Week',
            }, // 👈 Hide month toggle
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerStyle: const HeaderStyle(
              formatButtonVisible: false, // hide month/week switch
              titleCentered: true,
            ),
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.blueAccent,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.deepPurple,
                shape: BoxShape.circle,
              ),
              outsideDaysVisible: false,
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _selectedDay == null
                ? const Center(child: Text('Select a day to view completed tasks'))
                : ListView(
              children: getTasksForDay(_selectedDay!).map((todo) {
                return ListTile(
                  title: Text(todo.title),
                  subtitle: Text(
                    "Priority: ${todo.priority} | Est. Time: ${todo.estimatedTime} min",
                  ),
                  leading:
                  const Icon(Icons.check_circle, color: Colors.green),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

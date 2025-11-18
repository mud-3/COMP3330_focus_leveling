import 'package:flutter/material.dart';
import '../../data/models/study_session.dart';
import '../../data/repository/session_repository.dart';
import '../../data/repository/task_repository.dart';
import '../constants/colors.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final SessionRepository _sessionRepo = SessionRepository();
  final TaskRepository _taskRepo = TaskRepository();

  bool _isWeeklyView = true;
  DateTime _selectedDate = DateTime.now();
  List<StudySession> _sessions = [];
  Map<String, int> _xpByDate = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    if (_isWeeklyView) {
      _sessions = await _sessionRepo.getSessionsByDate(_selectedDate);
    } else {
      // Load month data
      final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
      final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
      _sessions = await _sessionRepo.getSessionsByDate(_selectedDate);
      _xpByDate = await _sessionRepo.getXpByDateRange(firstDay, lastDay);
    }

    setState(() => _isLoading = false);
  }

  void _toggleView() {
    setState(() {
      _isWeeklyView = !_isWeeklyView;
      _loadData();
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: tdBGColor,
      appBar: AppBar(
        backgroundColor: tdBGColor,
        elevation: 0,
        title: const Text('Calendar'),
        actions: [
          // Test data button
          IconButton(
            icon: const Icon(Icons.science),
            tooltip: 'Add Test Data',
            onPressed: () async {
              await _sessionRepo.addFakeTestSessions();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Test data added! Refreshing...'),
                  duration: Duration(seconds: 2),
                ),
              );
              _loadData();
            },
          ),
          // Clear data button
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear All Data',
            onPressed: () async {
              // Show confirmation dialog
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear All Sessions?'),
                  content: const Text('This will delete all session data. This action cannot be undone.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Clear', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await _sessionRepo.clearAllSessions();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All sessions cleared!'),
                    duration: Duration(seconds: 2),
                  ),
                );
                _loadData();
              }
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: _toggleView,
              icon: Icon(_isWeeklyView ? Icons.calendar_month : Icons.view_week),
              label: Text(_isWeeklyView ? 'Monthly' : 'Weekly'),
              style: ElevatedButton.styleFrom(
                backgroundColor: tdBlue.withValues(alpha: 0.15),
                foregroundColor: tdBlue,
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Top part: Date selector
                _isWeeklyView
                    ? _buildWeeklyDateBar()
                    : _buildMonthlyCalendar(),
                // Bottom part: Time blocks
                Expanded(child: _buildTimeBlocks()),
              ],
            ),
    );
  }

  Widget _buildWeeklyDateBar() {
    final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (index) {
          final date = startOfWeek.add(Duration(days: index));
          final isSelected = date.day == _selectedDate.day &&
              date.month == _selectedDate.month &&
              date.year == _selectedDate.year;

          return GestureDetector(
            onTap: () => _onDateSelected(date),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? tdBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    _getWeekdayName(date.weekday),
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected ? Colors.white : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildMonthlyCalendar() {
    final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
    final startWeekday = firstDay.weekday;
    final daysInMonth = lastDay.day;

    // Calculate days to show (including previous/next month padding)
    final totalCells = ((daysInMonth + startWeekday - 1) / 7).ceil() * 7;

    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // Month/Year selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  _onDateSelected(DateTime(_selectedDate.year, _selectedDate.month - 1));
                },
              ),
              Text(
                '${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  _onDateSelected(DateTime(_selectedDate.year, _selectedDate.month + 1));
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Weekday headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              final dayOffset = index - (startWeekday - 1);

              if (dayOffset < 0 || dayOffset >= daysInMonth) {
                return Container(); // Empty cell
              }

              final date = DateTime(_selectedDate.year, _selectedDate.month, dayOffset + 1);
              final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              final xp = _xpByDate[dateKey] ?? 0;
              final color = _getXpColor(xp);

              final isSelected = date.day == _selectedDate.day &&
                  date.month == _selectedDate.month &&
                  date.year == _selectedDate.year;

              return GestureDetector(
                onTap: () => _onDateSelected(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: color,
                    border: isSelected ? Border.all(color: tdBlue, width: 2) : null,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      (dayOffset + 1).toString(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: xp > 50 ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeBlocks() {
    if (_sessions.isEmpty) {
      return const Center(
        child: Text(
          'No sessions for this date',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 24, // 24 hours
      itemBuilder: (context, hour) {
        final hourSessions = _sessions.where((session) {
          final startHour = session.startTime.hour;
          final endTime = session.endTime ?? DateTime.now();
          final endHour = endTime.hour;
          return startHour <= hour && endHour >= hour;
        }).toList();

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hour label
            SizedBox(
              width: 60,
              child: Text(
                '${hour.toString().padLeft(2, '0')}:00',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            // Time block area
            Expanded(
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.grey.shade300, width: 0.5),
                  ),
                ),
                child: Stack(
                  children: hourSessions.map((session) {
                    return _buildSessionBlock(session, hour);
                  }).toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSessionBlock(StudySession session, int hour) {
    final startTime = session.startTime;
    final endTime = session.endTime ?? DateTime.now();

    // Calculate position and height in minutes
    final startMinute = startTime.hour == hour ? startTime.minute : 0;
    final endMinute = endTime.hour == hour ? endTime.minute : 60;

    final topOffset = (startMinute / 60) * 60;
    final height = ((endMinute - startMinute) / 60) * 60;

    if (height <= 0) return Container();

    return Positioned(
      top: topOffset,
      left: 0,
      right: 0,
      height: height,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: tdBlue.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          '${session.subject} (${_formatDuration(session.duration ?? 0)})',
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Color _getXpColor(int xp) {
    if (xp == 0) return Colors.white;
    if (xp < 50) return Colors.green.shade100;
    if (xp < 100) return Colors.green.shade300;
    if (xp < 200) return Colors.green.shade500;
    return Colors.green.shade700;
  }

  String _getWeekdayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return '${hours}h ${mins}m';
    }
    return '${mins}m';
  }
}

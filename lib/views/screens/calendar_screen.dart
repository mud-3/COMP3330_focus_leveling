/// Calendar Screen
///
/// Displays user's work session history in calendar format.
/// Features monthly heatmap and detailed daily timeline view.
///
/// **Features**:
/// - Monthly calendar grid with date selection
/// - Heatmap coloring based on XP earned per day
/// - Selected day session timeline (scrollable hourly view)
/// - Session time blocks with category colors
/// - Total XP and duration for selected day
/// - Month navigation (prev/next)
///
/// **Heatmap Colors**:
/// - No activity: Light grey
/// - 1-50 XP: Light green
/// - 51-100 XP: Medium green
/// - 101-150 XP: Dark green
/// - 151+ XP: Darkest green
///
/// **Day View**:
/// - 24-hour timeline (00:00 to 23:00)
/// - Scrollable to view all hours
/// - Session blocks positioned by start/end time
/// - Blocks colored by category
/// - Session name and duration displayed
/// - No overlapping blocks (handled in test data generation)
///
/// **Interactions**:
/// - Tap date: Show sessions for that day
/// - Tap prev/next: Navigate months
/// - Scroll day view: See all hours and sessions
/// - Tap session block: View session details (future feature)
///
/// **State Management**:
/// - SessionViewModel: Fetch sessions by date/range
/// - Local state: Selected date, month, XP map
///
/// **Data Loading**:
/// - On mount: Load current month's XP data
/// - On date select: Load sessions for that day
/// - On month change: Reload XP data for new month
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/study_session.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../constants/neobrutalism_theme.dart';
import '../widgets/neo_button.dart';
import '../widgets/record_session_modal.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with WidgetsBindingObserver {
  bool _isWeeklyView = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Just trigger a rebuild when SessionViewModel notifies
    Provider.of<SessionViewModel>(context);
  }

  Future<Map<String, dynamic>> _fetchData() async {
    final sessions = await Provider.of<SessionViewModel>(
      context,
      listen: false,
    ).getSessionsByDate(_selectedDate);

    Map<String, int> xpByDate = {};
    if (!_isWeeklyView) {
      final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
      final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
      xpByDate = await Provider.of<SessionViewModel>(
        context,
        listen: false,
      ).getXpByDateRange(firstDay, lastDay);
    }

    return {'sessions': sessions, 'xpByDate': xpByDate};
  }

  void _toggleView() {
    setState(() {
      _isWeeklyView = !_isWeeklyView;
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeoTheme.background,
      appBar: AppBar(
        backgroundColor: NeoTheme.background,
        elevation: 0,
        title: const Text(
          'Calendar',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: NeoButton(
              onPressed: () => _showRecordSessionModal(context),
              icon: Icons.history_edu,
              label: 'Record',
              color: NeoTheme.primary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: NeoButton(
              onPressed: _toggleView,
              icon: _isWeeklyView ? Icons.calendar_month : Icons.view_week,
              label: _isWeeklyView ? 'Monthly' : 'Weekly',
              color: NeoTheme.white,
              textColor: NeoTheme.primary,
            ),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data =
              snapshot.data ??
              {'sessions': <StudySession>[], 'xpByDate': <String, int>{}};
          final sessions = data['sessions'] as List<StudySession>;
          final xpByDate = data['xpByDate'] as Map<String, int>;

          return Column(
            children: [
              // Top part: Date selector
              _isWeeklyView
                  ? _buildWeeklyDateBar()
                  : _buildMonthlyCalendar(xpByDate),
              // Bottom part: Time blocks
              Expanded(child: _buildTimeBlocks(sessions)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWeeklyDateBar() {
    final startOfWeek = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      color: NeoTheme.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (index) {
          final date = startOfWeek.add(Duration(days: index));
          final isSelected =
              date.day == _selectedDate.day &&
              date.month == _selectedDate.month &&
              date.year == _selectedDate.year;

          return GestureDetector(
            onTap: () => _onDateSelected(date),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? NeoTheme.primary : Colors.transparent,
                borderRadius: NeoTheme.neoRadius,
                border: isSelected ? NeoTheme.neoBorder : null,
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

  Widget _buildMonthlyCalendar(Map<String, int> xpByDate) {
    final firstDay = DateTime(_selectedDate.year, _selectedDate.month, 1);
    final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
    final startWeekday = firstDay.weekday;
    final daysInMonth = lastDay.day;

    // Calculate days to show (including previous/next month padding)
    final totalCells = ((daysInMonth + startWeekday - 1) / 7).ceil() * 7;

    return Container(
      padding: const EdgeInsets.all(16),
      color: NeoTheme.white,
      child: Column(
        children: [
          // Month/Year selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  _onDateSelected(
                    DateTime(_selectedDate.year, _selectedDate.month - 1),
                  );
                },
              ),
              Text(
                '${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  _onDateSelected(
                    DateTime(_selectedDate.year, _selectedDate.month + 1),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Weekday headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map(
                  (day) => Expanded(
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
                  ),
                )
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

              final date = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                dayOffset + 1,
              );
              final dateKey =
                  '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              final xp = xpByDate[dateKey] ?? 0;
              final color = _getXpColor(xp);

              final isSelected =
                  date.day == _selectedDate.day &&
                  date.month == _selectedDate.month &&
                  date.year == _selectedDate.year;

              return GestureDetector(
                onTap: () => _onDateSelected(date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(
                      color: isSelected ? NeoTheme.primary : Colors.black,
                      width: isSelected ? 3 : 1,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      (dayOffset + 1).toString(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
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

  Widget _buildTimeBlocks(List<StudySession> sessions) {
    if (sessions.isEmpty) {
      return const Center(
        child: Text(
          'No sessions for this date',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // Scrollable 24-hour timeline with session blocks
    const totalHours = 24;
    const hourHeight =
        90.0; // Each hour row is 80px tall (increased for better readability)

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        height: totalHours * hourHeight,
        child: Stack(
          children: [
            // Hour labels + background grid lines
            Column(
              children: List.generate(totalHours, (hour) {
                return SizedBox(
                  height: hourHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 60,
                        child: Text(
                          '${hour.toString().padLeft(2, '0')}:00',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colors.black, width: 1),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
            // Session blocks overlay (positioned absolutely within the 24h container)
            ...sessions.map((session) {
              final start = session.startTime;
              final end = session.endTime ?? start;

              // Skip sessions outside the selected date
              final dayStart = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
              );
              final dayEnd = DateTime(
                _selectedDate.year,
                _selectedDate.month,
                _selectedDate.day,
                23,
                59,
                59,
              );

              if (end.isBefore(dayStart) || start.isAfter(dayEnd)) {
                return const SizedBox.shrink();
              }

              // Filter out 0-minute sessions
              if (session.duration <= 0) {
                return const SizedBox.shrink();
              }

              // Calculate position from start of day in minutes
              final startMinutes = start
                  .difference(dayStart)
                  .inMinutes
                  .clamp(0, totalHours * 60);
              final endMinutes = end
                  .difference(dayStart)
                  .inMinutes
                  .clamp(0, totalHours * 60);

              // Convert minutes to pixels
              final top = (startMinutes / 60.0) * hourHeight;
              final heightMinutes = (endMinutes - startMinutes).clamp(
                5,
                totalHours * 60,
              );
              final height = (heightMinutes / 60.0) * hourHeight;

              return _buildSessionBlock(session, top, height, start, end);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionBlock(
    StudySession session,
    double top,
    double height,
    DateTime start,
    DateTime end,
  ) {
    return Positioned(
      top: top,
      left: 68,
      right: 0,
      height: height,
      child: GestureDetector(
        onTap: () => _showSessionDetails(session, start, end),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),
          decoration: BoxDecoration(
            color: session.categoryColor != null
                ? Color(session.categoryColor!)
                : NeoTheme.primary,
            borderRadius: NeoTheme.neoRadius,
            border: NeoTheme.neoBorder,
            boxShadow: NeoTheme.neoShadow,
          ),
          child: ClipRect(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availableHeight = constraints.maxHeight - 4; // Padding
                final showTitle = availableHeight >= 14;
                final showTime = availableHeight >= 28;

                if (!showTitle) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        session.sessionName ??
                            session.todoTitle ??
                            session.categoryName ??
                            'Session',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          height: 1.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (showTime)
                        Text(
                          '${start.hour}:${start.minute.toString().padLeft(2, '0')} - ${end.hour}:${end.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 8,
                            color: Colors.black87,
                            height: 1.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showSessionDetails(StudySession session, DateTime start, DateTime end) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(session.sessionName ?? 'Session Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (session.todoTitle != null) Text('Task: ${session.todoTitle}'),
            if (session.categoryName != null)
              Text('Category: ${session.categoryName}'),
            const SizedBox(height: 8),
            Text(
              'Time: ${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')} - ${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}',
            ),
            Text('Duration: ${_formatDuration(session.duration)}'),
            const SizedBox(height: 8),
            Text('XP Earned: ${session.xpEarned}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

Color _getXpColor(int xp) {
  if (xp == 0) return NeoTheme.white;
  if (xp < 25) return NeoTheme.secondary.withValues(alpha: 0.3);
  if (xp < 50) return NeoTheme.secondary.withValues(alpha: 0.6);
  if (xp < 100) return NeoTheme.secondary.withValues(alpha: 0.8);
  return NeoTheme.secondary;
}

String _getWeekdayName(int weekday) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return days[weekday - 1];
}

String _getMonthName(int month) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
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

void _showRecordSessionModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const RecordSessionModal(),
  );
}

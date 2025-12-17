import 'package:flutter/material.dart';
import 'package:pooja/screens/profile_screen.dart';
import 'package:pooja/screens/timetable_screen.dart';
import 'package:pooja/screens/chat_screen.dart';
import 'package:pooja/screens/notify_screen.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:lottie/lottie.dart';

// Firebase / Storage imports
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// NOTE: Assignment, parseAssignedList, ScheduleService, VerticalTimeline,
// PeriodProgressIndicator, and supporting classes are kept AS-IS
// from the original code for logic preservation.

// PeriodNotification model is defined in notify_screen.dart to avoid duplicate
// type definitions across files; home_screen.dart imports notify_screen.dart
// so the shared type is already available.

// -----------------------------------------------------------------------------
// 0. DATA MODEL: Assignment Model (KEPT AS-IS)
// -----------------------------------------------------------------------------
class Assignment {
  final String day;
  final String time; // e.g., "09:00 - 09:50"
  final String subject;
  final String facultyCode;
  final String section;
  final String reminder;

  Assignment({
    required this.day,
    required this.time,
    required this.subject,
    required this.facultyCode,
    required this.section,
    this.reminder = '',
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'time': time,
        'subject': subject,
        'facultyCode': facultyCode,
        'section': section,
        'reminder': reminder,
      };

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        day: json['day'] as String,
        time: json['time'] as String,
        subject: json['subject'] as String,
        facultyCode: json['facultyCode'] as String,
        section: json['section'] as String,
        reminder: json['reminder'] as String? ?? '',
      );

  DateTime get startTime {
    final parts = time.split(' - ');
    final timeString = parts.first.replaceAll('.', ':');
    final now = DateTime.now();
    try {
      final timeParts = timeString.split(':');
      final hour = int.parse(timeParts.first);
      final minute = int.parse(timeParts.last);
      return DateTime(now.year, now.month, now.day, hour, minute);
    } catch (e) {
      debugPrint(
          'Warning: Failed to parse Assignment start time "$time". Error: $e');
      return DateTime.now().subtract(const Duration(hours: 1));
    }
  }

  DateTime get endTime {
    final parts = time.split(' - ');
    final timeString = parts.last.replaceAll('.', ':');
    final now = DateTime.now();
    try {
      final timeParts = timeString.split(':');
      final hour = int.parse(timeParts.first);
      final minute = int.parse(timeParts.last);
      return DateTime(now.year, now.month, now.day, hour, minute);
    } catch (e) {
      debugPrint(
          'Warning: Failed to parse Assignment end time "$time". Error: $e');
      return DateTime.now().subtract(const Duration(hours: 1));
    }
  }

  bool get isCurrentPeriod {
    final now = DateTime.now();
    final currentDay = DateFormat('EEE').format(now);
    return currentDay == day && now.isAfter(startTime) && now.isBefore(endTime);
  }
}

// -----------------------------------------------------------------------------
// Parse timetable map from TimeTableScreen (KEPT AS-IS)
// -----------------------------------------------------------------------------
List<Assignment> parseAssignedList(List<Map<String, String>> assignedPeriods) {
  return assignedPeriods.map((period) {
    return Assignment(
      day: period['day'] ?? 'N/A',
      time: period['time'] ?? 'N/A',
      subject: period['subject'] ?? 'N/A',
      facultyCode: period['faculty'] ?? 'N/A',
      section: period['section'] ?? 'I MCA',
      reminder: period['reminder'] ?? '',
    );
  }).toList();
}

// -----------------------------------------------------------------------------
// Firebase & Local Schedule Service (KEPT AS-IS)
// -----------------------------------------------------------------------------
class ScheduleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Generate user-specific cache key
  String _getCacheKey(String facultyId) => 'faculty_schedule_$facultyId';

  Future<void> saveSchedule(String facultyId, List<Assignment> schedule) async {
    final scheduleJson = schedule.map((a) => a.toJson()).toList();

    try {
      await _db.collection('facultySchedules').doc(facultyId).set({
        'schedule': scheduleJson,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error saving schedule: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_getCacheKey(facultyId), jsonEncode(scheduleJson));
  }

  Future<List<Assignment>> loadSchedule(String facultyId) async {
    final prefs = await SharedPreferences.getInstance();
    final localData = prefs.getString(_getCacheKey(facultyId));

    if (localData != null) {
      final List<dynamic> jsonList = jsonDecode(localData);
      return jsonList.map((json) => Assignment.fromJson(json)).toList();
    }

    try {
      final doc = await _db.collection('facultySchedules').doc(facultyId).get();
      if (doc.exists) {
        final List<dynamic> jsonList = doc.data()!['schedule'];
        await prefs.setString(_getCacheKey(facultyId), jsonEncode(jsonList));
        return jsonList.map((json) => Assignment.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading schedule: $e');
    }

    return [];
  }
}

// -----------------------------------------------------------------------------
// SCHEDULE TIMELINE WIDGET (KEPT AS-IS)
// -----------------------------------------------------------------------------
class VerticalTimeline extends StatefulWidget {
  final List<Assignment> assignments;
  final String totalHours;
  final List<String> daysToDisplay;

  const VerticalTimeline({
    super.key,
    required this.assignments,
    required this.totalHours,
    required this.daysToDisplay,
  });

  @override
  State<VerticalTimeline> createState() => _VerticalTimelineState();
}

class _VerticalTimelineState extends State<VerticalTimeline> {
  Timer? _animationTimer;

  @override
  void initState() {
    super.initState();
    _animationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.assignments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber, size: 60, color: Colors.amber.shade700),
              const SizedBox(height: 15),
              const Text(
                'No Timetable Approved Yet.',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 5),
              const Text(
                'Use the central calendar icon below to submit your schedule for approval.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    }

    final Map<String, List<Assignment>> assignmentsByDay = {};
    for (var a in widget.assignments) {
      assignmentsByDay.putIfAbsent(a.day, () => []).add(a);
    }

    assignmentsByDay.forEach((_, list) {
      list.sort((a, b) => a.startTime.compareTo(b.startTime));
    });

    final List<String> sortedDays =
        widget.daysToDisplay.where(assignmentsByDay.containsKey).toList();

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                color: Colors.indigo.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Approved Weekly Schedule 📅',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Total Teaching Load: ${widget.totalHours}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (sortedDays.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 20),
                child: Center(
                  child: Text(
                    ' All scheduled classes for this week are complete!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.blue.shade700,
                        fontStyle: FontStyle.italic),
                  ),
                ),
              ),
            ...sortedDays.map((day) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 15, bottom: 8),
                    child: Text(
                      day.toUpperCase(),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Colors.indigo.shade600,
                      ),
                    ),
                  ),
                  _buildDailyTimeline(assignmentsByDay[day]!),
                ],
              );
            }),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyTimeline(List<Assignment> dailyAssignments) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: dailyAssignments.length,
      itemBuilder: (context, index) {
        final assignment = dailyAssignments[index];
        final isCurrent = assignment.isCurrentPeriod;
        final hasReminder = assignment.reminder.isNotEmpty;
        final isLast = index == dailyAssignments.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 25,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isCurrent ? Colors.green : Colors.indigo,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: PeriodProgressIndicator(
                          assignment: assignment,
                          nextAssignment: dailyAssignments[index + 1],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Card(
                    elevation: isCurrent ? 8 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: isCurrent
                            ? Colors.green.shade400
                            : Colors.grey.shade200,
                        width: isCurrent ? 2 : 1,
                      ),
                    ),
                    color: isCurrent ? Colors.green.shade50 : Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            assignment.time,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            assignment.subject,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: isCurrent
                                  ? Colors.green.shade900
                                  : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Section: ${assignment.section}',
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey.shade600),
                          ),
                          if (hasReminder) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: _buildReminderText(assignment.reminder),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReminderText(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.sticky_note_2_outlined,
            size: 16, color: Colors.blue.shade700),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.blue.shade900),
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------------------
// WIDGET: PeriodProgressIndicator (KEPT AS-IS)
// ----------------------------------------------------------------------
class PeriodProgressIndicator extends StatelessWidget {
  final Assignment assignment;
  final Assignment nextAssignment;

  const PeriodProgressIndicator({
    super.key,
    required this.assignment,
    required this.nextAssignment,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrent = assignment.isCurrentPeriod;

    Color lineColor = Colors.indigo;
    if (isCurrent) {
      lineColor = Colors.green;
    } else if (now.isAfter(assignment.endTime) &&
        now.isBefore(nextAssignment.startTime)) {
      lineColor = Colors.grey.shade400;
    }

    double elapsedPercentage = 0.0;
    if (isCurrent) {
      final totalDuration = assignment.endTime.difference(assignment.startTime);
      final elapsedDuration = now.difference(assignment.startTime);

      if (totalDuration.inMilliseconds > 0) {
        elapsedPercentage =
            elapsedDuration.inMilliseconds / totalDuration.inMilliseconds;
        elapsedPercentage = elapsedPercentage.clamp(0.0, 1.0);
      }
    }

    return Container(
      width: 2,
      color: Colors.grey.shade400,
      child: isCurrent
          ? LayoutBuilder(
              builder: (context, constraints) {
                final totalHeight = constraints.maxHeight;
                final animatedHeight = totalHeight * elapsedPercentage;

                return Stack(
                  children: [
                    Positioned.fill(
                      child: Container(color: Colors.indigo.shade100),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                        height: animatedHeight,
                        width: 2,
                        color: Colors.green,
                      ),
                    ),
                    Positioned(
                      top: animatedHeight.clamp(0, totalHeight - 12),
                      left: -5,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            )
          : Container(color: lineColor),
    );
  }
}

// -----------------------------------------------------------------------------
// HOME SCREEN (UI EDITED - CENTERING + WEATHER CARD)
// -----------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  final String firstName;
  final String? middleName;
  final String lastName;
  final String email;
  final String phoneNo;
  final List<String> assignments;

  const HomeScreen({
    super.key,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.email,
    required this.phoneNo,
    required this.assignments,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // LOGIC KEPT AS-IS
  final ScheduleService _scheduleService = ScheduleService();
  static const int _homeViewIndex = 0;
  static const int _profileViewIndex = 1;
  int _selectedIndex = _homeViewIndex;
  List<Assignment> _submittedSchedule = [];
  String _totalHours = '0 hours 0 minutes';
  List<String> _daysToDisplay = [];
  List<PeriodNotification> _notifications = [];
  Timer? _scheduleTimer;
  Set<String> _notifiedPeriods = {};
  String _location = 'Perundurai, Erode';
  int _temperature = 32;

  String get _fullName {
    final middle = widget.middleName != null && widget.middleName!.isNotEmpty
        ? '${widget.middleName} '
        : '';
    return '${widget.firstName} $middle${widget.lastName}';
  }

  String get _facultyId => widget.email;
  late List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _loadAndFilterSchedule();
    _initializeWidgetOptions();
    _startScheduleTimer();
  }

  @override
  void dispose() {
    _scheduleTimer?.cancel();
    super.dispose();
  }

  void _startScheduleTimer() {
    /* ... KEPT AS-IS ... */
    _scheduleTimer = Timer.periodic(
      const Duration(seconds: 30),
      (timer) {
        if (_submittedSchedule.isNotEmpty) {
          _checkTimetableForNotifications();
        }
        if (mounted) setState(() {});
      },
    );
  }

  void _checkTimetableForNotifications() {
    /* ... KEPT AS-IS ... */
    final now = DateTime.now();
    final day = DateFormat('EEE').format(now);
    final todayList = _submittedSchedule.where((a) => a.day == day).toList();

    for (var p in todayList) {
      final nKey = '${p.day}_${p.time}';
      final alertTime = p.startTime.subtract(const Duration(minutes: 5));

      if (now.isAfter(alertTime) &&
          now.isBefore(p.startTime) &&
          !_notifiedPeriods.contains(nKey)) {
        final note = PeriodNotification(
          title: 'Class Reminder: ${p.subject}',
          body:
              'Your class for ${p.subject} (${p.section}) starts in 5 minutes at ${TimeOfDay.fromDateTime(p.startTime).format(context)}.',
          time: now,
          isRead: false,
        );

        if (!mounted) return;
        setState(() {
          _notifications.insert(0, note);
          _notifiedPeriods.add(nKey);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(note.title),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else if (now.isAfter(p.endTime.add(const Duration(hours: 1)))) {
        _notifiedPeriods.remove(nKey);
      }
    }
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  void _updateNotifications(List<PeriodNotification>? list) {
    /* ... KEPT AS-IS ... */
    if (!mounted) return;
    setState(() => _notifications = list ?? []);
  }

  void _filterAssignmentsByDay(List<Assignment> schedule) {
    /* ... KEPT AS-IS ... */
    final now = DateTime.now();
    final current = now.weekday;
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    _daysToDisplay = days.where((day) {
      if (!schedule.any((a) => a.day == day)) return false;
      if (day == 'Sun') return false;

      final idx = days.indexOf(day) + 1;
      if (idx > current) return true;
      if (idx == current) {
        return schedule.any((a) => a.day == day && now.isBefore(a.endTime));
      }
      return false;
    }).toList();
  }

  void _loadAndFilterSchedule() async {
    /* ... KEPT AS-IS ... */
    final data = await _scheduleService.loadSchedule(_facultyId);

    if (!mounted) return;
    setState(() {
      _submittedSchedule = data;
      _calculateTotalHours(data);
      _filterAssignmentsByDay(data);
      _initializeWidgetOptions();
    });
  }

  void _initializeWidgetOptions() {
    /* ... KEPT AS-IS ... */
    _widgetOptions = [
      VerticalTimeline(
        assignments: _submittedSchedule,
        totalHours: _totalHours,
        daysToDisplay: _daysToDisplay,
      ),
      ProfileScreen(
        firstName: widget.firstName,
        middleName: widget.middleName,
        lastName: widget.lastName,
        email: widget.email,
        phoneNo: widget.phoneNo,
        assignments: widget.assignments,
      ),
    ];
  }

  void _calculateTotalHours(List<Assignment> schedule) {
    /* ... KEPT AS-IS ... */
    const int periodMinutes = 50;
    final total = schedule.length * periodMinutes;
    final h = total ~/ 60;
    final m = total % 60;
    _totalHours = '$h hours $m minutes';
  }

  void _navigateToTimetable() async {
    /* ... KEPT AS-IS ... */
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TimeTableScreen(facultyName: _fullName),
      ),
    );

    if (result != null && result is List<Map<String, String>>) {
      final newSchedule = parseAssignedList(result);
      await _scheduleService.saveSchedule(_facultyId, newSchedule);

      if (!mounted) return;
      setState(() {
        _submittedSchedule = newSchedule;
        _calculateTotalHours(newSchedule);
        _filterAssignmentsByDay(newSchedule);
        _initializeWidgetOptions();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Timetable for ${_submittedSchedule.length} periods saved successfully!'),
        ),
      );
    }
  }

  void _navigateToChat() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ChatScreen(facultyName: _fullName)),
      );

  void _navigateToNotification() async {
    /* ... KEPT AS-IS ... */
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NotifyScreen(
          notifications: _notifications,
          onNotificationsUpdated: _updateNotifications,
        ),
      ),
    );
  }

  void _onItemTapped(int bottomBarItemIndex) {
    /* ... KEPT AS-IS ... */
    setState(() {
      if (bottomBarItemIndex == 0) {
        _selectedIndex = _profileViewIndex;
      } else if (bottomBarItemIndex == 1) {
        _selectedIndex = _homeViewIndex;
      }
    });
  }

  Widget _buildNavItem(int bottomBarItemIndex, IconData icon, String label) {
    /* ... KEPT AS-IS ... */
    final int targetViewIndex =
        bottomBarItemIndex == 0 ? _profileViewIndex : _homeViewIndex;
    final bool isSelected = _selectedIndex == targetViewIndex;

    return Expanded(
      child: SizedBox(
        height: kBottomNavigationBarHeight,
        child: InkWell(
          onTap: () => _onItemTapped(bottomBarItemIndex),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color:
                    isSelected ? Colors.indigo.shade700 : Colors.grey.shade500,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? Colors.indigo.shade700
                      : Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon() {
    /* ... KEPT AS-IS ... */
    return Stack(
      children: [
        IconButton(
          icon: Icon(
            Icons.notifications_active,
            color: Colors.white,
          ),
          onPressed: _navigateToNotification,
        ),
        if (_unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              child: Center(
                child: Text(
                  _unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // EDITED: Updated Weather Card to match the style of the image referred to
  Widget _buildWeatherAndHydrationCard(BuildContext context) {
    final bool isHot = _temperature >= 30;
    final IconData weatherIcon = isHot ? Icons.wb_sunny : Icons.cloud_queue;
    final Color iconColor =
        isHot ? Colors.orange.shade600 : Colors.blue.shade400;

    return Container(
      margin: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
      padding: const EdgeInsets.all(20.0),
      // Use light, neutral background like the image
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // Weather Icon (Sun/Cloud)
          Icon(weatherIcon, color: iconColor, size: 38),
          const SizedBox(width: 15),

          // Temperature
          Text(
            '$_temperature°',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 25),

          // Location and Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isHot ? 'High Temp' : 'Pleasant',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isHot ? Colors.red.shade700 : Colors.blue.shade700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _location,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // UI EDITED: Main Build method with centered faculty name and "Home" title
  @override
  Widget build(BuildContext context) {
    final bool isHomeSelected = _selectedIndex == _homeViewIndex;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Stack(
        children: [
          // Main content
          isHomeSelected
              ? CustomScrollView(
                  slivers: <Widget>[
                    // SliverAppBar for the home screen (CENTERED TITLE + "HOME" ONLY)
                    SliverAppBar(
                      floating: true,
                      pinned: true,
                      snap: true,
                      expandedHeight: 120.0,
                      backgroundColor: Colors.indigo.shade700,
                      foregroundColor: Colors.white,
                      // EDITED: Show only "Home" here
                      title: const Text(
                        'Home',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      actions: isHomeSelected ? [_buildNotificationIcon()] : [],
                      flexibleSpace: FlexibleSpaceBar(
                        // EDITED: Centered title for faculty name
                        centerTitle: true,
                        titlePadding: const EdgeInsets.only(bottom: 16),
                        title: Text(
                          _fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // SliverList to contain the main body content
                    SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          _buildWeatherAndHydrationCard(context),
                          Center(
                            child: _widgetOptions.elementAt(_selectedIndex),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Center(
                  child: _widgetOptions.elementAt(_selectedIndex),
                ),
          // Floating Bot Button in bottom right corner
          if (isHomeSelected)
            Positioned(
              bottom: 50,
              right: 10,
              child: GestureDetector(
                onTap: _navigateToChat,
                child: Transform.scale(
                  scale: 1.5,
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Lottie.asset(
                      'assets/RobotSaludando.json',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        surfaceTintColor: Colors.white,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        elevation: 10,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(0, Icons.person, 'Profile'),
              const SizedBox(width: 40),
              _buildNavItem(1, Icons.home, 'Home'),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToTimetable,
        backgroundColor: Colors.indigo.shade700,
        foregroundColor: Colors.white,
        tooltip: 'Go to Timetable',
        elevation: 8,
        shape: const CircleBorder(),
        child: const Icon(Icons.calendar_month, size: 30),
      ),
    );
  }
}

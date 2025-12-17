import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// 1. Import the CommunityScreen for navigation
import 'community_screen.dart';

// Import the RequestScreen
import 'request_screen.dart';

// Global Firebase instances
final FirebaseFirestore _firestore = FirebaseFirestore.instance;
final FirebaseAuth _auth = FirebaseAuth.instance;

// -----------------------------------------------------------------------------
// FIXED: Removed hardcoded faculty names so the table starts empty (White)
// instead of showing "Red" assignments that persist after user deletion.
// -----------------------------------------------------------------------------
const Map<String, Map<String, dynamic>> timetableData = {
  'A': {
    'section': 'I MCA - A',
    'advisor': ' | Dr.K.Chitra & Ms.P.Dhar  Ms.P.Dharanisri',
    'schedule': {
      'Mon': [
        {'time': '8.45-9.35', 'subject': 'SE', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DBT', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'DSA Lab CC1', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'DSA Lab CC1', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'CP', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'CP', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'CP', 'faculty': ''},
      ],
      'Tue': [
        {'time': '8.45-9.35', 'subject': 'DBT', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DSA', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'SE', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'AM', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'OS (PD)/P&T (PV)', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'DSA', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'PSP', 'faculty': ''},
      ],
      'Wed': [
        {'time': '8.45-9.35', 'subject': 'AM', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DSA', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'DBT Lab CC1', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'DBT Lab CC1', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'MP-I', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'MP-I', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'MP-I', 'faculty': ''},
      ],
      'Thu': [
        {'time': '8.45-9.35', 'subject': 'DBT Lab CC1', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DBT Lab CC1', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'PSP (T)', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'PSP (T)', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'DSA Lab CC1', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'DSA Lab CC1', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'SE', 'faculty': ''},
      ],
      'Fri': [
        {'time': '8.45-9.35', 'subject': 'SE', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DBT', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'DSA Lab CC1', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'AM', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'COD (KC)/P&T (PV)', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'PSP', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'Portal (CC1)', 'faculty': ''},
      ],
      'Sat': [
        {'time': '8.45-9.35', 'subject': 'OS (PD)/P&T (TK)', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'OS (PD)/P&T (TK)', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'COD (KC)/P&T (SH)', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'COD (KC)/P&T (SH)', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'COUN', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'SPD', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'LIB', 'faculty': ''},
      ],
      'Sun': [], // Explicitly empty/excluded
    },
  },
  'B': {
    'section': 'I MCA - B',
    'advisor': 'Ms.T.Kalpana & Mr.S.B.Karthikeyan',
    'schedule': {
      'Mon': [
        {'time': '8.45-9.35', 'subject': 'DSA', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'AM', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'DSA Lab CC2', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'DSA Lab CC2', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'CP (PV,MP)', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'SE', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'CP', 'faculty': ''},
      ],
      'Tue': [
        {'time': '8.45-9.35', 'subject': 'DBT', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DSA', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'SE', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'DBT Lab CC2', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'OS (PD)/P&T (SBK)', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'MP-I (CC2)', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'DSA', 'faculty': ''},
      ],
      'Wed': [
        {'time': '8.45-9.35', 'subject': 'SE', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DBT', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'AM', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'PSP', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'MP-I', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'MP-I', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'MP-I', 'faculty': ''},
      ],
      'Thu': [
        {'time': '8.45-9.35', 'subject': 'DBT Lab CC2', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DBT Lab CC2', 'faculty': ''},
        {'time': '10.45-11 Safe', 'subject': 'PSP (T)', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'DSA Lab CC2', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'DSA', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'DBT', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'SE', 'faculty': ''},
      ],
      'Fri': [
        {'time': '8.45-9.35', 'subject': 'DSA Lab CC2', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'DSA Lab CC2', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'AM', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'PSP', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'COD (KC)/P&T (PV)', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'COD (KC)/P&T (MS)', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'Portal (CC2)', 'faculty': ''},
      ],
      'Sat': [
        {'time': '8.45-9.35', 'subject': 'OS (PD)/P&T (TKL)', 'faculty': ''},
        {'time': '9.35-10.25', 'subject': 'OS (PD)/P&T (SBK)', 'faculty': ''},
        {'time': '10.45-11.35', 'subject': 'COD (KC)/P&T (MS)', 'faculty': ''},
        {'time': '11.35-12.25', 'subject': 'COD (KC)/P&T (MS)', 'faculty': ''},
        {'time': '1.25-2.15', 'subject': 'COUN', 'faculty': ''},
        {'time': '2.15-3.05', 'subject': 'LIB', 'faculty': ''},
        {'time': '3.25-4.15', 'subject': 'SPD', 'faculty': ''},
      ],
      'Sun': [], // Explicitly empty/excluded
    },
  },
};

// PeriodToSubstitute is defined in request_screen.dart and reused here.

// -----------------------------------------------------------------------------
class TimeTableScreen extends StatefulWidget {
  final String facultyName;
  const TimeTableScreen({super.key, required this.facultyName});

  @override
  State<TimeTableScreen> createState() => _TimeTableScreenState();
}

class _TimeTableScreenState extends State<TimeTableScreen> {
  // --- STATE AND LOGIC VARIABLES ---
  Map<String, List<Map<String, String>>> _currentSchedule = {};
  Map<String, Map<String, List<Map<String, String>>>> _savedSchedules = {};
  Map<String, String> _periodReminders = {};
  bool _isLoading = true;
  bool _isEditing = false;
  String _selectedSectionKey = 'A';
  List<String> _periodTimes = [];
  static const List<String> _sectionKeys = ['A', 'B'];
  static const List<String> _allDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  String get _facultyCode => _auth.currentUser?.email ?? 'UnknownFaculty';
  Map<String, dynamic> get _currentSectionData => timetableData[_selectedSectionKey]!;
  String get _currentSectionName => _currentSectionData['section'] as String;
  String get _currentAdvisorName => _currentSectionData['advisor'] as String;
  // ----------------------------------------------

  // --- LOGIC METHODS ---
  @override
  void initState() {
    super.initState();
    _initializeDefaultSchedule();
    _loadFacultyTimetable();
  }

  void _changeSection(String? newKey) {
    if (newKey == null || newKey == _selectedSectionKey) return;
    if (_isEditing) {
      _showSnackBar('Please submit or discard changes before switching sections.', Colors.red);
      return;
    }
    _savedSchedules[_selectedSectionKey] = _currentSchedule;
    setState(() {
      _selectedSectionKey = newKey;
      _initializeDefaultSchedule();
    });
    _loadFacultyTimetable();
  }

  void _initializeDefaultSchedule() {
    final scheduleData = timetableData[_selectedSectionKey]!['schedule'];
    _currentSchedule = (_allDays.map((day) {
      final periods = scheduleData[day] ?? [];
      return MapEntry(
        day,
        (periods as List).map((p) => Map<String, String>.from(p as Map)).toList(),
      );
    }).where((e) => e.value.isNotEmpty).toList())
        .fold({}, (map, entry) => map..[entry.key] = entry.value);

    if (_savedSchedules.containsKey(_selectedSectionKey)) {
      _applySavedSchedule(_savedSchedules[_selectedSectionKey]!);
    }
    _periodTimes = _extractPeriodTimes(_currentSchedule);
  }

  List<String> _extractPeriodTimes(Map<String, List<Map<String, String>>> schedule) {
    if (schedule.isEmpty || schedule.values.isEmpty) return [];
    final populatedDays = schedule.values.where((list) => list.isNotEmpty).toList();
    if (populatedDays.isEmpty) return [];
    final longestDay = populatedDays.reduce((a, b) => a.length > b.length ? a : b);
    return longestDay.map((p) => p['time']!).toList();
  }

  void _applySavedSchedule(Map<String, List<Map<String, String>>> saved) {
    _periodReminders = {};
    saved.forEach((day, savedPeriods) {
      final currentPeriods = _currentSchedule[day];
      if (currentPeriods != null) {
        for (int i = 0; i < currentPeriods.length && i < savedPeriods.length; i++) {
          final savedPeriod = savedPeriods[i];
          final facultyCode = savedPeriod['faculty'] ?? '';
          final reminderText = savedPeriod['reminder'] ?? '';

          if (facultyCode.isNotEmpty) {
            currentPeriods[i]['faculty'] = facultyCode;
            currentPeriods[i]['section'] = savedPeriod['section'] ?? _currentSectionName;

            if (reminderText.isNotEmpty && facultyCode == _facultyCode) {
              final periodTime = currentPeriods[i]['time']!;
              final reminderKey = '${day}_${periodTime}_$_selectedSectionKey';
              _periodReminders[reminderKey] = reminderText;
            }
          } else {
            currentPeriods[i]['faculty'] = '';
            currentPeriods[i].remove('section');
          }
        }
      }
    });
  }

  Future<void> _loadFacultyTimetable() async {
    setState(() => _isLoading = true);
    final user = _auth.currentUser;
    if (user == null) {
      if (kDebugMode) print('Warning: User not authenticated.');
      setState(() => _isLoading = false);
      return;
    }
    try {
      final doc = await _firestore.collection('faculties').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        _savedSchedules = {};
        for (final key in _sectionKeys) {
          if (data.containsKey('timetable_$key')) {
            final storedSection = data['timetable_$key'] as Map<String, dynamic>;
            _savedSchedules[key] = storedSection.map(
              (day, periods) => MapEntry(
                day,
                (periods as List).map((p) => Map<String, String>.from(p as Map)).toList(),
              ),
            );
          }
        }

        _initializeDefaultSchedule();
        _showSnackBar(
            'Timetable loaded.',
            Colors.blue);
      } else {
        _showSnackBar('No saved data found. Starting with default.', Colors.orange);
      }
      setState(() {
        _periodTimes = _extractPeriodTimes(_currentSchedule);
      });
    } catch (e) {
      if (kDebugMode) print('Error loading timetable: $e');
      _showSnackBar('Error loading data.', Colors.orange);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleAssignment(String day, int periodIndex) {
    if (_isLoading) return;
    final period = _currentSchedule[day]![periodIndex];
    final currentFaculty = period['faculty'];
    setState(() {
      _isEditing = true;
      if (currentFaculty == _facultyCode) {
        // Deselect
        period['faculty'] = '';
        period.remove('section');
        period.remove('reminder');
        _periodReminders.remove('${day}_${period['time']}_$_selectedSectionKey');
      } else if (currentFaculty == null || currentFaculty.isEmpty) {
        // Select
        period['faculty'] = _facultyCode;
        period['section'] = _currentSectionName;
      } else {
        // Assigned to other
        _showSnackBar('Period already assigned to $currentFaculty.', Colors.red);
        _isEditing = false;
      }
    });
  }

  List<Map<String, String>> _extractAssignedPeriods(
      String facultyCode, Map<String, Map<String, List<Map<String, String>>>> allSchedules) {
    final List<Map<String, String>> assignedList = [];
    allSchedules.forEach((sectionKey, schedule) {
      final sectionName = timetableData[sectionKey]!['section'] as String;
      schedule.forEach((day, periods) {
        for (var period in periods) {
          if (period['faculty'] == facultyCode) {
            final periodTime = period['time']!;
            final reminderKey = '${day}_${periodTime}_$sectionKey';
            final reminderText = _periodReminders[reminderKey] ?? period['reminder'] ?? '';
            assignedList.add({
              'day': day,
              'time': periodTime,
              'subject': period['subject'] ?? 'N/A',
              'faculty': facultyCode,
              'section': sectionName,
              'reminder': reminderText,
            });
          }
        }
      });
    });
    return assignedList;
  }

  void _submitAndGoHome() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final user = _auth.currentUser;
    final navigateBack = () {
      if (mounted) {
        final assigned = _extractAssignedPeriods(_facultyCode, _savedSchedules);
        Navigator.pop(context, assigned);
      }
    };

    if (user == null) {
      _showSnackBar('Not authenticated. Changes not saved.', Colors.red);
      navigateBack();
      return;
    }

    try {
      _savedSchedules[_selectedSectionKey] = _currentSchedule;
      for (final day in _currentSchedule.keys) {
        for (final period in _currentSchedule[day]!) {
          if (period['faculty'] == _facultyCode) {
            final reminderKey = '${day}_${period['time']}_$_selectedSectionKey';
            final reminderText = _periodReminders[reminderKey];
            if (reminderText != null && reminderText.isNotEmpty) {
              period['reminder'] = reminderText;
            } else {
              period.remove('reminder');
            }
          } else {
            period.remove('reminder');
          }
        }
      }

      final Map<String, dynamic> firestoreData = {};
      _savedSchedules.forEach((key, value) {
        firestoreData['timetable_$key'] = value;
      });
      await _firestore
          .collection('faculties')
          .doc(user.uid)
          .set(firestoreData, SetOptions(merge: true));
      _showSnackBar('Timetable saved successfully!', Colors.green);
    } catch (e) {
      if (kDebugMode) print('Error saving timetable: $e');
      _showSnackBar('Error saving timetable. Please try again.', Colors.red);
    } finally {
      setState(() => _isLoading = false);
      _isEditing = false;
      navigateBack();
    }
  }

  Future<void> _buildRemainderDialog() async {
    final assignedPeriods = _currentSchedule.entries
        .expand((entry) {
          final day = entry.key;
          return entry.value
              .where((period) => period['faculty'] == _facultyCode)
              .map((period) {
            final reminderKey = '${day}_${period['time']}_$_selectedSectionKey';
            return {
              'day': day,
              'time': period['time']!,
              'subject': period['subject']!,
              'key': reminderKey,
              'initialReminder': _periodReminders[reminderKey] ?? '',
            };
          });
        })
        .toList()
      ..sort((a, b) =>
          _allDays.indexOf(a['day'] as String).compareTo(_allDays.indexOf(b['day'] as String)));

    if (assignedPeriods.isEmpty) {
      _showSnackBar('You must assign periods before adding reminders.', Colors.orange);
      return;
    }

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add/Edit Reminders'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: assignedPeriods.length,
              itemBuilder: (context, index) {
                final period = assignedPeriods[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Card(
                    elevation: 1,
                    child: ListTile(
                      title: Text('${period['subject']} (${period['time']})'),
                      subtitle: Text('${period['day']} - Section $_selectedSectionKey'),
                      trailing: const Icon(Icons.edit, color: Colors.indigo),
                      onTap: () async {
                        await _editPeriodReminder(
                          period['day'] as String,
                          period['time'] as String,
                          period['subject'] as String,
                          period['key'] as String,
                          period['initialReminder'] as String,
                        );
                        Navigator.of(context).pop();
                        _buildRemainderDialog();
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _editPeriodReminder(
      String day, String time, String subject, String key, String initialReminder) async {
    TextEditingController controller = TextEditingController(text: initialReminder);
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Reminder for $subject on $day'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'e.g., Homework: Read chapter 5, Project: Demo tomorrow',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final newReminder = controller.text.trim();
                setState(() {
                  if (newReminder.isNotEmpty) {
                    _periodReminders[key] = newReminder;
                  } else {
                    _periodReminders.remove(key);
                  }
                  _isEditing = true;
                });
                _showSnackBar('Reminder saved for $subject!', Colors.green);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToRequestSubstitute() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _BuildPeriodSelectionSheet(
        schedule: _currentSchedule,
        currentSectionName: _currentSectionName,
        onPeriodSelected: (day, time, subject) {
          final period = PeriodToSubstitute(
            day: day,
            timeSlot: time,
            subject: subject,
            section: _currentSectionName,
            requesterFacultyId: _facultyCode,
            requesterFacultyName: widget.facultyName,
          );

          Navigator.pop(context);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RequestScreen(period: period),
            ),
          );
        },
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- UI METHODS ---
  Widget _buildActionButtons() {
    final commonButtonStyle = ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      backgroundColor: Colors.indigo.shade50,
      foregroundColor: Colors.indigo.shade800,
      side: BorderSide(color: Colors.indigo.shade200),
      elevation: 2,
    );

    final submitButtonStyle = ElevatedButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
      backgroundColor: Colors.green.shade700,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      elevation: 5,
    );

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ElevatedButton.icon(
                    onPressed: _buildRemainderDialog,
                    style: commonButtonStyle,
                    icon: const Icon(Icons.alarm_add_outlined, size: 20),
                    label: const Text('Reminder', style: TextStyle(fontSize: 14)),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: ElevatedButton.icon(
                    onPressed: _navigateToRequestSubstitute,
                    style: commonButtonStyle,
                    icon: const Icon(Icons.swap_horiz, size: 20),
                    label: const Text('Request Sub', style: TextStyle(fontSize: 14)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: _submitAndGoHome,
            style: submitButtonStyle,
            child: Text(_isEditing ? 'SAVE & FINISH' : 'GO BACK TO HOME'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Welcome, ${widget.facultyName.split(' ').first}!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.indigo.shade900),
                ),
                Icon(
                  _isEditing ? Icons.edit_note : Icons.check_circle_outline,
                  color: _isEditing ? Colors.orange : Colors.green,
                  size: 30,
                )
              ],
            ),
            const Divider(height: 15),
            Text(
              'Advisor: $_currentAdvisorName',
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _selectedSectionKey,
              items: _sectionKeys.map((key) {
                return DropdownMenuItem(
                  value: key,
                  child: Text('Section ${timetableData[key]!['section']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                );
              }).toList(),
              onChanged: _changeSection,
              decoration: InputDecoration(
                labelText: 'Currently Viewing',
                labelStyle: TextStyle(color: Colors.indigo.shade600),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.indigo.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.indigo.shade300, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.indigo.shade800, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                filled: true,
                fillColor: Colors.indigo.shade50.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimetableTable() {
    final days = _allDays;
    final times = _periodTimes;
    final columnWidths = <int, TableColumnWidth>{
      0: const FixedColumnWidth(80),
    };
    for (var i = 1; i <= times.length; i++) {
      columnWidths[i] = const IntrinsicColumnWidth(flex: 1.0);
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Table(
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.grey.shade300, width: 1.0),
            ),
            columnWidths: columnWidths,
            children: [
              TableRow(
                decoration: BoxDecoration(color: Colors.indigo.shade600),
                children: [
                  const TableCell(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                      child: Center(
                          child: Text('Day/Time',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12))),
                    ),
                  ),
                  ...times.map((time) => TableCell(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
                          alignment: Alignment.center,
                          child: Text(time.replaceAll('-', '\n'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 10)),
                        ),
                      )),
                ],
              ),
              ...days.asMap().entries.map((dayEntry) {
                final String day = dayEntry.value;
                final List<Map<String, String>> dayPeriods = _currentSchedule[day] ?? [];
                
                return TableRow(
                  children: [
                    TableCell(
                      verticalAlignment: TableCellVerticalAlignment.middle,
                      child: Container(
                        padding: const EdgeInsets.all(4.0),
                        color: Colors.indigo.shade50,
                        alignment: Alignment.center,
                        height: 60,
                        child: Text(day,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black87)),
                      ),
                    ),
                    ...times.asMap().entries.map((timeEntry) {
                      final int periodIndex = timeEntry.key;
                      final String time = timeEntry.value;

                      if (dayPeriods.length <= periodIndex) {
                        return const TableCell(child: SizedBox(height: 60));
                      }

                      final period = dayPeriods[periodIndex];
                      final String subject = period['subject'] ?? '';
                      final String faculty = period['faculty'] ?? '';
                      final bool isAssignedToMe = faculty == _facultyCode;
                      final bool isAssignedToOther = faculty.isNotEmpty && !isAssignedToMe;
                      final String reminderText = _periodReminders['${day}_${time}_$_selectedSectionKey'] ?? '';

                      final Color cellColor = isAssignedToMe ? Colors.green.shade600 : Colors.white;
                      final Color textColor = isAssignedToMe ? Colors.white : Colors.black87;

                      return TableCell(
                        child: InkWell(
                          onTap: () => _toggleAssignment(day, periodIndex),
                          child: Container(
                            height: 60,
                            padding: const EdgeInsets.all(4.0),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: cellColor,
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  subject,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isAssignedToOther ? Colors.red.shade800 : textColor,
                                  ),
                                ),
                                if (isAssignedToOther)
                                  Text(
                                    'by $faculty',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 8, color: Colors.red.shade400, fontStyle: FontStyle.italic),
                                ),
                                if (isAssignedToMe && reminderText.isNotEmpty)
                                  const Icon(Icons.notifications_active, size: 10, color: Colors.yellowAccent)
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Timetable Assignment'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.people_alt_rounded),
          color: Colors.white,
          onPressed: () {
            try {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CommunityScreen(),
                ),
              );
            } catch (e) {
              if (kDebugMode) {
                print('Error: Could not navigate to CommunityScreen.');
              }
            }
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(),
                        Padding(
                          padding: const EdgeInsets.only(top: 10, left: 16.0, right: 16.0),
                          child: Text(
                            'Tap on a period to assign/unassign',
                            style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontStyle: FontStyle.italic),
                          ),
                        ),
                        _buildTimetableTable(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                _buildActionButtons(),
              ],
            ),
    );
  }
}

class _BuildPeriodSelectionSheet extends StatelessWidget {
  final Map<String, List<Map<String, String>>> schedule;
  final String currentSectionName;
  final Function(String day, String time, String subject) onPeriodSelected;

  const _BuildPeriodSelectionSheet({
    required this.schedule,
    required this.currentSectionName,
    required this.onPeriodSelected,
  });

  @override
  Widget build(BuildContext context) {
    final assignedPeriods = schedule.entries
        .expand((entry) {
          final day = entry.key;
          return entry.value
              .where((period) => (period['faculty'] ?? '').isNotEmpty)
              .map((period) => {
                    'day': day,
                    'time': period['time']!,
                    'subject': period['subject']!,
                    'faculty': period['faculty']!,
                    'section': period['section']!,
                  });
        });

    final facultyCode = FirebaseAuth.instance.currentUser?.email ?? 'UnknownFaculty';
    final myPeriods = assignedPeriods
        .where((p) => p['faculty'] == facultyCode && p['section'] == currentSectionName)
        .toList();

    if (myPeriods.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Text(
            'You have no assigned periods in this section to request a substitute for.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      minChildSize: 0.25,
      maxChildSize: 0.9,
      builder: (_, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Select Period to Request Substitute',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade800),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: myPeriods.length,
                itemBuilder: (context, index) {
                  final period = myPeriods[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: ListTile(
                      title: Text(
                        '${period['subject']} (${period['time']})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text('${period['day']} - ${period['section']}'),
                      trailing: const Icon(Icons.chevron_right, color: Colors.green),
                      onTap: () {
                        onPeriodSelected(
                          period['day']!,
                          period['time']!,
                          period['subject']!,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
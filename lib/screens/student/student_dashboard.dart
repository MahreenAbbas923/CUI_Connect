import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import 'all_events.dart';
import 'my_events.dart';
import 'student_profile.dart';
import 'event_details.dart';

class StudentDashboardScreen extends StatefulWidget {
  final String studentId;

  const StudentDashboardScreen({super.key, required this.studentId});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  int _currentIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      StudentHomeTab(studentId: widget.studentId),
      AllEventsScreen(studentId: widget.studentId),
      MyEventsScreen(studentId: widget.studentId),
      StudentProfileScreen(studentId: widget.studentId),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF8B5CF6),
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search_rounded), label: 'Events'),
            BottomNavigationBarItem(icon: Icon(Icons.event_note_outlined), activeIcon: Icon(Icons.event_note_rounded), label: 'My Events'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class StudentHomeTab extends StatelessWidget {
  final String studentId;
  const StudentHomeTab({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    final student = HardcodedData.getStudentById(studentId) ?? {"name": "Student"};
    final allEvents = HardcodedData.getAllEvents();
    final topEvents = allEvents.take(3).toList(); // Show a few upcoming events

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Welcome back,', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    Text(
                      student['name'],
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
                    ),
                  ],
                ),
                const CircleAvatar(
                  backgroundColor: Color(0xFFD8B4FE),
                  child: Icon(Icons.person, color: Colors.white),
                )
              ],
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFFD8B4FE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Discover Campus', style: TextStyle(color: Colors.white, fontSize: 16)),
                        SizedBox(height: 8),
                        Text('Find and join events from 5 different societies!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Icon(Icons.celebration, color: Colors.white, size: 48),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Featured Events', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    // This is handled by BottomNav theoretically, so we could just use a callback, or navigate
                    // For simplicity, we just leave it as is or push a new route
                  },
                  child: const Text('View All', style: TextStyle(color: Color(0xFF8B5CF6))),
                )
              ],
            ),
            const SizedBox(height: 16),
            ...topEvents.map((e) => Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(e['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${e['date']} • ${e['societyName']}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => EventDetailsScreen(studentId: studentId, event: e)));
                },
              ),
            ))
          ],
        ),
      ),
    );
  }
}


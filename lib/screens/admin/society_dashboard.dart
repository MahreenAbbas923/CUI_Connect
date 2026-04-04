import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import 'manage_events.dart';
import 'create_event.dart';
import 'society_profile.dart';

class SocietyDashboardScreen extends StatefulWidget {
  final String societyId;
  const SocietyDashboardScreen({super.key, required this.societyId});

  @override
  State<SocietyDashboardScreen> createState() => _SocietyDashboardScreenState();
}

class _SocietyDashboardScreenState extends State<SocietyDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      SocietyHomeTab(societyId: widget.societyId),
      ManageEventsScreen(societyId: widget.societyId),
      CreateEventScreen(societyId: widget.societyId),
      SocietyProfileScreen(societyId: widget.societyId),
    ];

    return Scaffold(
      body: screens[_currentIndex],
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
            setState(() { _currentIndex = index; });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.edit_calendar_outlined), activeIcon: Icon(Icons.edit_calendar), label: 'Events'),
            BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), activeIcon: Icon(Icons.add_circle), label: 'Create'),
            BottomNavigationBarItem(icon: Icon(Icons.business_outlined), activeIcon: Icon(Icons.business), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class SocietyHomeTab extends StatelessWidget {
  final String societyId;
  const SocietyHomeTab({super.key, required this.societyId});

  @override
  Widget build(BuildContext context) {
    final societyInfo = HardcodedData.societies.firstWhere((s) => s["id"] == societyId);
    final societyEvents = HardcodedData.getEventsBySociety(societyId);
    
    int totalRegistrations = 0;
    for (var ev in societyEvents) {
      totalRegistrations += (ev['registeredCount'] as int);
    }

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
                    const Text('Welcome back, Admin', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    Text(
                      societyInfo['name'],
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
                    ),
                  ],
                ),
                const CircleAvatar(
                  backgroundColor: Color(0xFF8B5CF6),
                  child: Icon(Icons.admin_panel_settings, color: Colors.white),
                )
              ],
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCircle('EVENTS', societyEvents.length.toString()),
                _buildStatCircle('REGS', totalRegistrations.toString()),
                _buildStatCircle('RATING', '4.8'),
              ],
            ),
            const SizedBox(height: 48),
            const Text('Recent Events', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (societyEvents.isEmpty)
               const Text("No events hosted yet. Go to Create to add one!")
            else
               ...societyEvents.take(3).map((e) => Card(
                 margin: const EdgeInsets.only(bottom: 12),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                 child: ListTile(
                   title: Text(e['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                   subtitle: Text('${e['registeredCount']} registered'),
                   trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                 ),
               )),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCircle(String label, String value) {
    return Container(
      width: 80,
      height: 80,
      decoration: const BoxDecoration(
        color: Color(0xFFFAF5FF),
        shape: BoxShape.circle,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF8B5CF6))),
        ],
      ),
    );
  }
}

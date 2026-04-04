import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import '../../widgets/event_card.dart';
import 'event_details.dart';

class MyEventsScreen extends StatefulWidget {
  final String studentId;
  const MyEventsScreen({super.key, required this.studentId});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _cancelRegistration(String eventId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Registration'),
        content: const Text('Are you sure you want to cancel your registration for this event?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('No')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              HardcodedData.cancelRegistration(widget.studentId, eventId);
              Navigator.pop(ctx);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration cancelled.')));
            },
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> myEvents = HardcodedData.getStudentEvents(widget.studentId);
    
    // Simplistic split based on hardcoded dates, or just show all as upcoming since it's 2026.
    List<Map<String, dynamic>> upcomingEvents = myEvents; // In reality, filter by DateTime.now()
    List<Map<String, dynamic>> pastEvents = []; // Leaving empty for this demo since dates are in 2026

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'My Events',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
            ),
          ),
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF8B5CF6),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF8B5CF6),
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Past'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildEventList(upcomingEvents, true),
                _buildEventList(pastEvents, false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventList(List<Map<String, dynamic>> events, bool isUpcoming) {
    if (events.isEmpty) {
      return Center(
        child: Text(
          isUpcoming ? 'You have no upcoming events.' : 'No past events.',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24.0),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return EventCard(
          event: event,
          onTap: () {
             Navigator.push(
               context,
               MaterialPageRoute(
                 builder: (context) => EventDetailsScreen(studentId: widget.studentId, event: event),
               )
             ).then((_) => setState((){}));
          },
          trailing: isUpcoming 
            ? IconButton(
                icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                onPressed: () => _cancelRegistration(event['id']),
              )
            : null,
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import 'view_registrations.dart';

class ManageEventsScreen extends StatefulWidget {
  final String societyId;
  const ManageEventsScreen({super.key, required this.societyId});

  @override
  State<ManageEventsScreen> createState() => _ManageEventsScreenState();
}

class _ManageEventsScreenState extends State<ManageEventsScreen> {
  // Simple search filter
  String _searchQuery = '';

  void _deleteEvent(String eventId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure you want to delete this event? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              HardcodedData.deleteEvent(eventId);
              Navigator.pop(ctx);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Event deleted.')));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final societyInfo = HardcodedData.societies.firstWhere((s) => s["id"] == widget.societyId);
    List<Map<String, dynamic>> societyEvents = HardcodedData.getEventsBySociety(widget.societyId);

    if (_searchQuery.isNotEmpty) {
      societyEvents = societyEvents.where((e) => e['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manage ${societyInfo['name']} Events',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
                ),
                const SizedBox(height: 8),
                const Text('Administration & Event Oversight', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Filter events by name...',
                    prefixIcon: const Icon(Icons.search),
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  onChanged: (val) {
                    setState(() { _searchQuery = val; });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: societyEvents.isEmpty
                ? const Center(child: Text('No events found.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    itemCount: societyEvents.length,
                    itemBuilder: (context, index) {
                      final event = societyEvents[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event['category'], style: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 12, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Text(event['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(event['date'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                  const SizedBox(width: 16),
                                  const Icon(Icons.people, size: 14, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text('${event['registeredCount']} / ${event['capacity']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        // Edit logic placeholder (would show a form pre-populated)
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit feature tap!')));
                                      },
                                      child: const Text('Edit'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E)), // Green
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(builder: (context) => ViewRegistrationsScreen(eventId: event['id'])),
                                        ).then((_) => setState(() {}));
                                      },
                                      child: const Text('View Regs', style: TextStyle(fontSize: 12)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteEvent(event['id']),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

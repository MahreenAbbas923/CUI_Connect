import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';

class EventDetailsScreen extends StatefulWidget {
  final String studentId;
  final Map<String, dynamic> event;

  const EventDetailsScreen({
    super.key,
    required this.studentId,
    required this.event,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  void _handleRegister() {
    bool isRegistered = HardcodedData.getStudentEvents(
      widget.studentId,
    ).any((e) => e["id"] == widget.event["id"]);

    if (isRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You are already registered for this event!'),
        ),
      );
      return;
    }

    if (widget.event['capacity'] <= widget.event['registeredCount']) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Event is fully booked!')));
      return;
    }

    if (widget.event['ticketPrice'] != 'Free') {
      // Show buy ticket alert
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Buy Ticket'),
          content: Text(
            'This event requires a ticket: ${widget.event['ticketPrice']}.\nConfirm purchase?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                HardcodedData.registerForEvent(
                  widget.studentId,
                  widget.event["id"],
                );
                Navigator.pop(ctx);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ticket purchased and registered!'),
                  ),
                );
              },
              child: const Text('Buy'),
            ),
          ],
        ),
      );
    } else {
      HardcodedData.registerForEvent(widget.studentId, widget.event["id"]);
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Successfully registered for event!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-fetch event to get updated registered count
    final currentEvent = HardcodedData.getAllEvents().firstWhere(
      (e) => e["id"] == widget.event["id"],
    );

    bool isRegistered = HardcodedData.getStudentEvents(
      widget.studentId,
    ).any((e) => e["id"] == currentEvent["id"]);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Event Details',
          style: TextStyle(color: Color(0xFF1E1B2E)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF1E3A3A)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F0),
                borderRadius: BorderRadius.circular(24.0),
                image: const DecorationImage(
                  image: NetworkImage(
                    "https://via.placeholder.com/400x200/1E3A3A/FFFFFF?text=Event+Banner",
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    currentEvent['category'],
                    style: const TextStyle(
                      color: Color(0xFFF5A623),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  currentEvent['ticketPrice'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF5A623),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              currentEvent['title'],
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E1B2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Organized by ${currentEvent['societyName']}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A3A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              currentEvent['description'],
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Icon(Icons.location_on, color: Color(0xFFF5A623)),
                const SizedBox(width: 8),
                Text(
                  currentEvent['venue'],
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.calendar_today, color: Color(0xFFF5A623)),
                const SizedBox(width: 8),
                Text(
                  '${currentEvent['date']} at ${currentEvent['time']}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.people, color: Color(0xFFF5A623)),
                const SizedBox(width: 8),
                Text(
                  '${currentEvent['registeredCount']} / ${currentEvent['capacity']} Registered',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: isRegistered ? null : _handleRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: isRegistered
                    ? Colors.grey
                    : const Color(0xFF1E3A3A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              child: Text(
                isRegistered ? 'ALREADY REGISTERED' : 'REGISTER FOR EVENT',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

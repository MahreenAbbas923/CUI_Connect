import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import 'manage_students.dart'; // We can push this to manage explicitly

class ViewRegistrationsScreen extends StatelessWidget {
  final String eventId;
  const ViewRegistrationsScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    final event = HardcodedData.getAllEvents().firstWhere((e) => e["id"] == eventId);
    final registrations = HardcodedData.getEventRegistrations(eventId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrations', style: TextStyle(color: Color(0xFF1E1B2E))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF8B5CF6)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              event['title'],
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
            ),
            const SizedBox(height: 8),
            Text(
              '${registrations.length} registered students',
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                       Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => ManageStudentsScreen(eventId: eventId))
                       );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)), // Red
                    child: const Text('Manage (Remove)', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: registrations.isEmpty
                ? const Center(child: Text("No registrations yet."))
                : ListView.builder(
                    itemCount: registrations.length,
                    itemBuilder: (context, index) {
                      final student = registrations[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFD8B4FE),
                          child: Text(student['name'][0], style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(student['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${student['id']} • ${student['department']}'),
                        trailing: const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
                      );
                    },
                  ),
            )
          ],
        ),
      ),
    );
  }
}

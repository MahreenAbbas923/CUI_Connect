import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';

class ManageStudentsScreen extends StatefulWidget {
  final String eventId;
  const ManageStudentsScreen({super.key, required this.eventId});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  
  void _removeStudent(String studentId, String studentName) {
     showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Student'),
        content: Text('Remove $studentName from this event?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              HardcodedData.removeStudentFromEvent(studentId, widget.eventId);
              Navigator.pop(ctx);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Student removed.')));
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = HardcodedData.getAllEvents().firstWhere((e) => e["id"] == widget.eventId);
    final registrations = HardcodedData.getEventRegistrations(widget.eventId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Students', style: TextStyle(color: Color(0xFF1E1B2E))),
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
              'Removing students from: ${event['title']}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: registrations.isEmpty
                ? const Center(child: Text("No registrations to manage."))
                : ListView.builder(
                    itemCount: registrations.length,
                    itemBuilder: (context, index) {
                      final student = registrations[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Colors.grey,
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                          title: Text(student['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${student['id']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red),
                            onPressed: () => _removeStudent(student['id'], student['name']),
                          ),
                        ),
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

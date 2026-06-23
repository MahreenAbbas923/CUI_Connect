import 'package:flutter/material.dart';
import '../../data/firestore_service.dart';

class SocietyDetailScreen extends StatelessWidget {
  final Map<String, dynamic> society;

  const SocietyDetailScreen({super.key, required this.society});

  @override
  Widget build(BuildContext context) {
    final societyId = society['id'] ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A3A),
        elevation: 0,
        title: Text(
          society['name'] ?? 'Society Details',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Society Info Card
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      society['name'] ?? '',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      society['description'] ?? 'No description provided.',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.flag_outlined, 'Purpose', society['purpose'] ?? 'N/A'),
                    const SizedBox(height: 12),
                    _buildDetailRow(Icons.person_outline, 'Admin', society['adminName'] ?? 'N/A'),
                    const SizedBox(height: 12),
                    _buildDetailRow(Icons.email_outlined, 'Email', society['adminEmail'] ?? 'N/A'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Events Organized',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
            ),
            const SizedBox(height: 12),
            // Events List
            FutureBuilder<List<Map<String, dynamic>>>(
              future: FirestoreService.getEventsBySociety(societyId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final events = snapshot.data ?? [];

                if (events.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        children: [
                          Icon(Icons.event_busy_outlined, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text('No events organized yet.', style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(event['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A))),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(event['description'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(event['date'] ?? 'No date', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(width: 16),
                                const Icon(Icons.people, size: 14, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text('${event['registeredCount'] ?? 0} registered', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF1E3A3A)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 14, color: Colors.grey.shade800)),
            ],
          ),
        ),
      ],
    );
  }
}

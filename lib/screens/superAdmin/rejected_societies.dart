import 'package:flutter/material.dart';
import '../../data/firestore_service.dart';
import 'rejected_society_detail_screen.dart';

class RejectedSocietiesTab extends StatelessWidget {
  const RejectedSocietiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: FirestoreService.getAllSocietyApplications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final applications = snapshot.data ?? [];
        final rejectedApplications = applications.where((app) => app['status'] == 'rejected').toList();

        return rejectedApplications.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cancel_outlined, size: 64, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    Text('No rejected applications', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: rejectedApplications.length,
                itemBuilder: (context, index) {
                  final app = rejectedApplications[index];
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RejectedSocietyDetailScreen(application: app),
                          ),
                        );
                      },
                      title: Text(app['societyName'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A))),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Proposed by: ${app['studentName'] ?? ''}', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                },
              );
      },
    );
  }
}

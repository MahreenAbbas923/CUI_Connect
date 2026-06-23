import 'package:flutter/material.dart';

class RejectedSocietyDetailScreen extends StatelessWidget {
  final Map<String, dynamic> application;

  const RejectedSocietyDetailScreen({super.key, required this.application});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A3A),
        elevation: 0,
        title: Text(
          application['societyName'] ?? 'Application Details',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.cancel, color: Colors.red.shade700),
                  const SizedBox(width: 12),
                  const Text(
                    'Application Rejected',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            


            // Society Info Card
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SOCIETY DETAILS',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      application['societyName'] ?? '',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      application['description'] ?? 'No description provided.',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(Icons.flag_outlined, 'Purpose', application['purpose'] ?? 'N/A'),
                    const SizedBox(height: 12),
                    _buildDetailRow(Icons.person_outline, 'Proposed By', application['studentName'] ?? 'N/A'),
                    const SizedBox(height: 12),
                    _buildDetailRow(Icons.email_outlined, 'Email', application['studentEmail'] ?? 'N/A'),
                    const SizedBox(height: 12),
                    _buildDetailRow(Icons.school_outlined, 'Department', application['department'] ?? 'N/A'),
                  ],
                ),
              ),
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

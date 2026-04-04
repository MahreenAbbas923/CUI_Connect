import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import '../auth/society_admin_login.dart';

class SocietyProfileScreen extends StatelessWidget {
  final String societyId;
  const SocietyProfileScreen({super.key, required this.societyId});

  @override
  Widget build(BuildContext context) {
    final societyInfo = HardcodedData.societies.firstWhere((s) => s["id"] == societyId);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.business, size: 80, color: Color(0xFF8B5CF6)),
            const SizedBox(height: 16),
            Text(
              societyInfo['name'],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
            ),
            const SizedBox(height: 8),
            Text(
              societyInfo['description'],
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ListTile(
                leading: const Icon(Icons.email, color: Color(0xFF8B5CF6)),
                title: const Text('Admin Email'),
                subtitle: Text(societyInfo['adminEmail']),
              ),
            ),
            const Spacer(),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  minimumSize: const Size(double.infinity, 56),
                ),
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const SocietyAdminLoginScreen()),
                    (route) => false,
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('LOGOUT ADMIN'),
                  ],
                ),
            ),
          ],
        ),
      ),
    );
  }
}

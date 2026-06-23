import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/firestore_service.dart';
import '../../data/hardcoded_data.dart';
import 'manage_events.dart';
import 'create_event.dart';
import 'society_profile.dart';
import 'society_analytics.dart';
import '../auth/student_login.dart';

class SocietyDashboardScreen extends StatefulWidget {
  final String societyId;
  const SocietyDashboardScreen({super.key, required this.societyId, required societyName});

  @override
  State<SocietyDashboardScreen> createState() => _SocietyDashboardScreenState();
}

class _SocietyDashboardScreenState extends State<SocietyDashboardScreen> {
  int _currentIndex = 0;

  Future<bool> _onWillPop() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout?'),
          content: const Text('Are you sure you want to exit and logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No', style: TextStyle(color: Color(0xFF1E3A3A))),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E3A3A)),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Yes', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const StudentLoginScreen()),
          (route) => false,
        );
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      SocietyHomeTab(
        societyId: widget.societyId,
        onViewManage: () => setState(() => _currentIndex = 1),
        onViewCreate: () => setState(() => _currentIndex = 2),
      ),
      ManageEventsScreen(societyId: widget.societyId),
      CreateEventScreen(societyId: widget.societyId),
      SocietyAnalyticsScreen(societyId: widget.societyId),
      SocietyProfileScreen(societyId: widget.societyId),
    ];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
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
          selectedItemColor: const Color(0xFFF5A623),
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle:
          const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          elevation: 0,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.edit_calendar_outlined),
              activeIcon: Icon(Icons.edit_calendar_rounded),
              label: 'Events',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_circle_outline),
              activeIcon: Icon(Icons.add_circle_rounded),
              label: 'Create',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.analytics_outlined),
              activeIcon: const Icon(Icons.analytics_rounded),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.business_outlined),
              activeIcon: const Icon(Icons.business_rounded),
              label: 'Profile',
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class SocietyHomeTab extends StatelessWidget {
  final String societyId;
  final VoidCallback onViewManage;
  final VoidCallback onViewCreate;
  const SocietyHomeTab({
    super.key, 
    required this.societyId,
    required this.onViewManage,
    required this.onViewCreate,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        FirestoreService.getEventsBySociety(societyId),
        FirebaseFirestore.instance.collection('societies').doc(societyId).get(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F5F0),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final societyEvents = (snapshot.data?[0] as List<Map<String, dynamic>>?) ?? [];
        final societyDoc = snapshot.data?[1] as DocumentSnapshot?;
        final societyData = societyDoc?.data() as Map<String, dynamic>?;
        
        final societyName = societyData?['name'] ?? 'Society';

        int totalRegistrations = 0;
        for (var ev in societyEvents) {
          totalRegistrations += (ev['registeredCount'] as int? ?? 0);
        }

        return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header row ──────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Welcome back, Admin',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      Text(
                        societyName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A3A),
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF1E3A3A),
                    child: Text(
                      societyName.isNotEmpty
                          ? societyName[0].toUpperCase()
                          : 'S',
                      style: const TextStyle(
                        color: Color(0xFFF5A623),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Dark hero banner ────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A3A),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Admin Dashboard',
                            style: TextStyle(
                              color: Color(0xFFF5A623),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Manage your events & grow your community!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5A623),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Active Society',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Icon(
                      Icons.groups_rounded,
                      color: Color(0xFFF5A623),
                      size: 52,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Stats row ───────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.event_rounded,
                      label: 'Total Events',
                      value: societyEvents.length.toString(),
                      color: const Color(0xFFFFF3E0),
                      iconColor: const Color(0xFFF5A623),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.people_rounded,
                      label: 'Registrations',
                      value: totalRegistrations.toString(),
                      color: const Color(0xFFE8F5E9),
                      iconColor: const Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Quick actions ───────────────────────────────────────
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A3A),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildActionTile(
                      icon: Icons.add_circle_outline_rounded,
                      label: 'Create\nEvent',
                      onTap: onViewCreate,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildActionTile(
                      icon: Icons.edit_calendar_outlined,
                      label: 'Manage\nEvents',
                      onTap: onViewManage,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Recent events header ────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Events',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A3A),
                    ),
                  ),
                  Text(
                    '${societyEvents.length} total',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFF5A623),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ── Event list ──────────────────────────────────────────
              if (societyEvents.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded,
                          color: Colors.grey.shade400),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'No events yet. Go to Create to add one!',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...societyEvents.take(3).map(
                      (e) => Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.event_rounded,
                          color: Color(0xFFF5A623),
                          size: 22,
                        ),
                      ),
                      title: Text(
                        e['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A3A),
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.people_outline_rounded,
                                size: 13, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              '${e['registeredCount']} registered',
                              style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Color(0xFF1E3A3A),
                      ),
                      onTap: onViewManage,
                    ),
                  ),
                ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E3A3A),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFF5A623), size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
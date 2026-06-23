import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/firestore_service.dart';
import 'all_events.dart';
import 'my_events.dart';
import 'student_profile.dart';
import 'event_details.dart';
import '../auth/student_login.dart';

class StudentDashboardScreen extends StatefulWidget {
  final String studentId;

  const StudentDashboardScreen({super.key, required this.studentId});

  @override
  State<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  int _currentIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    _screens = [
      StudentHomeTab(
        studentId: widget.studentId,
        onViewAll: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      AllEventsScreen(studentId: widget.studentId),
      MyEventsScreen(studentId: widget.studentId),
      StudentProfileScreen(studentId: widget.studentId),
    ];
  }

  Future<bool> _onWillPop() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout?'),
          content: const Text(
            'Are you sure you want to stop browsing and logout?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'No',
                style: TextStyle(color: Color(0xFF1E3A3A)),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E3A3A),
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Yes',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      await FirebaseAuth.instance.signOut();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const StudentLoginScreen(),
          ),
              (route) => false,
        );
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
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
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
            elevation: 0,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search_outlined),
                activeIcon: Icon(Icons.search_rounded),
                label: 'Events',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.event_note_outlined),
                activeIcon: Icon(Icons.event_note_rounded),
                label: 'My Events',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME TAB — now uses FirestoreService
// ─────────────────────────────────────────────────────────────────────────────

class StudentHomeTab extends StatefulWidget {
  final String studentId;
  final VoidCallback onViewAll;

  const StudentHomeTab({
    super.key,
    required this.studentId,
    required this.onViewAll,
  });

  @override
  State<StudentHomeTab> createState() => _StudentHomeTabState();
}

class _StudentHomeTabState extends State<StudentHomeTab> {
  Map<String, dynamic>? _student;
  List<Map<String, dynamic>> _topEvents = [];
  Map<String, dynamic>? _application;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        FirestoreService.getStudentById(widget.studentId),
        FirestoreService.getAllEvents(),
      ]);

      final student = results[0] as Map<String, dynamic>?;
      _student = student;
      final allEvents = results[1] as List<Map<String, dynamic>>;

      // Recommendation Logic
      final studentDept = student?['department'] ?? '';
      final registeredEventIds = List<String>.from(student?['registeredEvents'] ?? []);
      
      List<Map<String, dynamic>> recommendedEvents = [];
      
      if (registeredEventIds.isNotEmpty) {
        final registeredEvents = allEvents.where((e) => registeredEventIds.contains(e['id'])).toList();
        final categories = registeredEvents.map((e) => e['category'] ?? '').toList();
        
        final Map<String, int> catCount = {};
        for (var cat in categories) {
          catCount[cat] = (catCount[cat] ?? 0) + 1;
        }
        
        String topCat = '';
        int maxCount = 0;
        catCount.forEach((cat, count) {
          if (count > maxCount) {
            maxCount = count;
            topCat = cat;
          }
        });
        
        recommendedEvents = allEvents.where((e) => e['category'] == topCat && !registeredEventIds.contains(e['id'])).toList();
      }
      
      if (recommendedEvents.length < 3 && studentDept.isNotEmpty) {
        final deptEvents = allEvents.where((e) {
          final cat = (e['category'] ?? '').toString().toLowerCase();
          return cat.contains(studentDept.toLowerCase()) && !registeredEventIds.contains(e['id']) && !recommendedEvents.contains(e);
        }).toList();
        
        recommendedEvents.addAll(deptEvents);
      }
      
      if (recommendedEvents.length < 3) {
        final otherEvents = allEvents.where((e) => !registeredEventIds.contains(e['id']) && !recommendedEvents.contains(e)).toList();
        recommendedEvents.addAll(otherEvents);
      }
      
      _topEvents = recommendedEvents.take(3).toList();

      final appId = student?['societyApplicationId'];
      if (appId != null) {
        _application = await FirestoreService.getStudentApplication(appId);
      }
    } catch (_) {
      // You can show an error message here if needed.
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F0),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final student = _student ?? {'name': 'Student'};

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                // Welcome row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome ${student['name'] ?? 'Student'}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A3A),
                          ),
                        ),
                      ],
                    ),
                    CircleAvatar(
                      backgroundColor: const Color(0xFF1E3A3A),
                      child: Text(
                        ((student['name'] ?? 'S') as String).isNotEmpty
                            ? ((student['name'] ?? 'S') as String)[0]
                            .toUpperCase()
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

                const SizedBox(height: 20),

                // Society application status banner
                if (_application != null) _buildApplicationBanner(),

                if (_application == null) ...[
                  _buildSocietyCta(),
                  const SizedBox(height: 20),
                ],

                // Hero card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A3A),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: const [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discover Campus',
                              style: TextStyle(
                                color: Color(0xFFF5A623),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Find and join events from societies!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16),
                      Icon(
                        Icons.celebration_rounded,
                        color: Color(0xFFF5A623),
                        size: 48,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Featured events
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recommended Events',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A3A),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onViewAll,
                      child: const Text(
                        'View All',
                        style: TextStyle(
                          color: Color(0xFFF5A623),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                if (_topEvents.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No events yet. Check back soon!',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ..._topEvents.map(
                        (e) => Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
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
                          e['title'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E3A3A),
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${e['date'] ?? ''} • ${e['societyName'] ?? ''}',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: Color(0xFF1E3A3A),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EventDetailsScreen(
                                studentId: widget.studentId,
                                event: e,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Society CTA card
  Widget _buildSocietyCta() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          '/society-request',
          arguments: widget.studentId,
        );

        if (result == true) {
          _loadData();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFF5A623).withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF5A623),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create a Society',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Color(0xFF1E3A3A),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Submit a request to start your own society',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFF1E3A3A),
            ),
          ],
        ),
      ),
    );
  }

  // Application status banner
  Widget _buildApplicationBanner() {
    final app = _application!;
    final status = (app['status'] ?? 'pending').toString();

    final isPending = status == 'pending';
    final isRejected = status == 'rejected';

    final Color color = isPending
        ? const Color(0xFFF5A623)
        : isRejected
        ? Colors.red
        : const Color(0xFF2E7D32);

    final IconData icon = isPending
        ? Icons.hourglass_top_rounded
        : isRejected
        ? Icons.cancel_outlined
        : Icons.check_circle_outline;

    final String label = isPending
        ? 'Society Request Pending'
        : isRejected
        ? 'Society Request Rejected'
        : 'Society Request Approved';

    final String sub = isPending
        ? 'Your request is under review by super admin'
        : isRejected
        ? (app['rejectionReason'] ?? 'Your request was not approved')
        : 'Congratulations! Log out and log back in.';

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          '/society-request',
          arguments: widget.studentId,
        );

        if (result == true) {
          _loadData();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
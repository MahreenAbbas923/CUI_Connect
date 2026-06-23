import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/firestore_service.dart';
import '../../data/gemini_service.dart';
import '../auth/student_login.dart';
import 'accepted_societies.dart';
import 'rejected_societies.dart';
import 'super_admin_analytics.dart';

class SuperAdminDashboardScreen extends StatefulWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  State<SuperAdminDashboardScreen> createState() => _SuperAdminDashboardScreenState();
}

class _SuperAdminDashboardScreenState extends State<SuperAdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A3A),
        elevation: 0,
        title: const Text(
          'Super Admin Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const StudentLoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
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
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          elevation: 0,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.pending_actions_outlined),
              activeIcon: Icon(Icons.pending_actions),
              label: 'Pending',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_circle_outline),
              activeIcon: Icon(Icons.check_circle),
              label: 'Accepted',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.cancel_outlined),
              activeIcon: Icon(Icons.cancel),
              label: 'Rejected',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.analytics_outlined),
              activeIcon: Icon(Icons.analytics),
              label: 'Analytics',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildPendingTab();
      case 1:
        return const AcceptedSocietiesTab();
      case 2:
        return const RejectedSocietiesTab();
      case 3:
        return const SuperAdminAnalyticsTab();
      default:
        return _buildPendingTab();
    }
  }

  Widget _buildPendingTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: FirestoreService.getAllSocietyApplications(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final applications = snapshot.data ?? [];
        final pendingApplications = applications.where((app) => app['status'] == 'pending').toList();

        return Column(
          children: [
            // Stats & Navigation Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: FirestoreService.getAllSocieties(),
                builder: (context, societiesSnapshot) {
                  final societies = societiesSnapshot.data ?? [];
                  final rejectedCount = applications.where((app) => app['status'] == 'rejected').length;
                  
                  return Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.groups,
                              label: 'My Societies',
                              value: societies.length.toString(),
                              color: const Color(0xFF2E7D32),
                              onTap: () => setState(() => _currentIndex = 1),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.pending_actions,
                              label: 'Pending',
                              value: pendingApplications.length.toString(),
                              color: const Color(0xFFF5A623),
                              onTap: () => setState(() => _currentIndex = 0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.cancel_outlined,
                              label: 'Rejected',
                              value: rejectedCount.toString(),
                              color: Colors.red,
                              onTap: () => setState(() => _currentIndex = 2),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.analytics_outlined,
                              label: 'Analytics',
                              value: 'Go',
                              color: const Color(0xFF1E88E5),
                              onTap: () => setState(() => _currentIndex = 3),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            // Requests Section
            Expanded(
              child: pendingApplications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No pending applications',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: pendingApplications.length,
                      itemBuilder: (context, index) {
                        return _buildApplicationCard(pendingApplications[index]);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }





  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A3A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicationCard(Map<String, dynamic> application) {
    return _AiReviewCard(application: application, onApprove: _approveApplication, onReject: _rejectApplication);
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  void _approveApplication(Map<String, dynamic> application) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Approve Society',
          style: TextStyle(
            color: Color(0xFF1E3A3A),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to approve "${application['societyName']}"?\n\nThis will create the society and make the student a Society Admin.',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF1E3A3A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirestoreService.approveSocietyApplication(
                  application['id'] ?? '',
                  application,
                );
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Society approved successfully!'),
                      backgroundColor: Color(0xFF2E7D32),
                    ),
                  );
                  setState(() {});
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to approve: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _rejectApplication(Map<String, dynamic> application) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Reject Society',
          style: TextStyle(
            color: Color(0xFF1E3A3A),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to reject "${application['societyName']}"?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF1E3A3A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirestoreService.rejectSocietyApplication(
                  application['id'] ?? '',
                );
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Society application rejected'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  setState(() {});
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to reject: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// AI Review Card Widget
// ─────────────────────────────────────────────────────────────
class _AiReviewCard extends StatefulWidget {
  final Map<String, dynamic> application;
  final void Function(Map<String, dynamic>) onApprove;
  final void Function(Map<String, dynamic>) onReject;

  const _AiReviewCard({
    required this.application,
    required this.onApprove,
    required this.onReject,
  });

  @override
  State<_AiReviewCard> createState() => _AiReviewCardState();
}

class _AiReviewCardState extends State<_AiReviewCard> {
  String? _aiVerdict;
  String? _aiReason;
  bool _isAnalyzing = false;
  bool _analyzed = false;

  Future<void> _analyzeApplication() async {
    setState(() => _isAnalyzing = true);
    final result = await GeminiService.reviewSocietyApplication(
      societyName: widget.application['societyName'] ?? '',
      description: widget.application['description'] ?? '',
      purpose: widget.application['purpose'] ?? '',
      studentName: widget.application['studentName'] ?? '',
      department: widget.application['department'] ?? '',
    );
    if (result != null) {
      // Parse the response
      final lines = result.trim().split('\n');
      String verdict = '';
      String reason = '';
      for (final line in lines) {
        if (line.startsWith('VERDICT:')) {
          verdict = line.replaceFirst('VERDICT:', '').trim();
        } else if (line.startsWith('REASON:')) {
          reason = line.replaceFirst('REASON:', '').trim();
        }
      }
      setState(() {
        _aiVerdict = verdict.isNotEmpty ? verdict : 'REVIEW';
        _aiReason = reason.isNotEmpty ? reason : result.trim();
        _analyzed = true;
        _isAnalyzing = false;
      });
    } else {
      setState(() {
        _aiVerdict = 'ERROR';
        _aiReason = 'Could not connect to AI. Check internet.';
        _analyzed = true;
        _isAnalyzing = false;
      });
    }
  }

  Color _verdictColor() {
    switch (_aiVerdict) {
      case 'APPROVE':
        return const Color(0xFF2E7D32);
      case 'REJECT':
        return Colors.red.shade700;
      default:
        return Colors.orange.shade700;
    }
  }

  IconData _verdictIcon() {
    switch (_aiVerdict) {
      case 'APPROVE':
        return Icons.check_circle_rounded;
      case 'REJECT':
        return Icons.cancel_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.application;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    app['societyName'] ?? 'Unknown Society',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A3A),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    app['status']?.toString().toUpperCase() ?? 'PENDING',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _row(Icons.person_outline, 'Student: ${app['studentName'] ?? 'N/A'}'),
            const SizedBox(height: 6),
            _row(Icons.email_outlined, 'Email: ${app['email'] ?? 'N/A'}'),
            const SizedBox(height: 6),
            _row(Icons.school_outlined, 'Department: ${app['department'] ?? 'N/A'}'),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            _label('Description'),
            const SizedBox(height: 4),
            Text(app['description'] ?? 'No description',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
            const SizedBox(height: 10),
            _label('Purpose'),
            const SizedBox(height: 4),
            Text(app['purpose'] ?? 'No purpose',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
            if (app['additionalInfo'] != null && app['additionalInfo'].toString().isNotEmpty) ...[
              const SizedBox(height: 10),
              _label('Additional Information'),
              const SizedBox(height: 4),
              Text(app['additionalInfo'],
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14)),
            ],

            const SizedBox(height: 16),

            // ── AI Analysis Card ────────────────────────────────────────
            if (!_analyzed && !_isAnalyzing)
              GestureDetector(
                onTap: _analyzeApplication,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A3A), Color(0xFF2E5A4A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome, color: Color(0xFFF5A623), size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Analyze with AI',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (_isAnalyzing)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A3A).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF1E3A3A),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('AI is reviewing...', style: TextStyle(color: Color(0xFF1E3A3A))),
                  ],
                ),
              ),

            if (_analyzed)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _verdictColor().withOpacity(0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _verdictColor().withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Color(0xFFF5A623), size: 16),
                        const SizedBox(width: 6),
                        const Text(
                          'AI Recommendation',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setState(() { _analyzed = false; _aiVerdict = null; _aiReason = null; }),
                          child: const Icon(Icons.refresh, size: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(_verdictIcon(), color: _verdictColor(), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          _aiVerdict ?? '',
                          style: TextStyle(
                            color: _verdictColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _aiReason ?? '',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Approve / Reject buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => widget.onReject(app),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      foregroundColor: Colors.red.shade800,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('REJECT'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => widget.onApprove(app),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('ACCEPT'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 16, color: Colors.grey.shade600),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: TextStyle(color: Colors.grey.shade700, fontSize: 13))),
    ],
  );

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
  );
}


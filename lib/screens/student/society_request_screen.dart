import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/firestore_service.dart';

class SocietyRequestScreen extends StatefulWidget {
  final String studentId;
  const SocietyRequestScreen({super.key, required this.studentId});

  @override
  State<SocietyRequestScreen> createState() => _SocietyRequestScreenState();
}

class _SocietyRequestScreenState extends State<SocietyRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _societyNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _purposeController = TextEditingController();
  final _additionalInfoController = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;

  // Student data loaded from Firestore
  Map<String, dynamic>? _studentData;
  // Existing application if any
  Map<String, dynamic>? _existingApplication;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      var student =
      await FirestoreService.getStudentById(widget.studentId);

      // Auto-create missing student document if it doesn't exist
      if (student == null) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null && user.uid == widget.studentId) {
          await FirebaseFirestore.instance.collection('students').doc(user.uid).set({
            'uid': user.uid,
            'name': 'Student',
            'email': user.email ?? '',
            'phone': '',
            'department': '',
            'registeredEvents': <String>[],
            'createdAt': FieldValue.serverTimestamp(),
          });
          student = await FirestoreService.getStudentById(widget.studentId);
        }
      }

      _studentData = student;

      // Check if student already has an application
      final appId = student?['societyApplicationId'];
      if (appId != null) {
        _existingApplication =
        await FirestoreService.getStudentApplication(appId);
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill out all required fields correctly.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _studentData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: User data not loaded. Please log in again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirestoreService.submitSocietyApplication({
        'studentUid': widget.studentId,
        'studentName': _studentData!['name'] ?? '',
        'email': user.email ?? '',
        'department': _studentData!['department'] ?? '',
        'contact': _studentData!['phone'] ?? '',
        'societyName': _societyNameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'purpose': _purposeController.text.trim(),
        'additionalInfo': _additionalInfoController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Society request submitted! Awaiting super admin review.'),
            backgroundColor: Color(0xFF2E7D32),
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pop(context, true); // true = refresh caller
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _withdrawApplication() async {
    final app = _existingApplication;
    if (app == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Withdraw Application',
            style: TextStyle(
                color: Color(0xFF1E3A3A), fontWeight: FontWeight.bold)),
        content: const Text(
            'Are you sure you want to withdraw your society application? You can submit a new one after withdrawing.',
            style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF1E3A3A))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    try {
      await FirestoreService.withdrawSocietyApplication(
          app['id'], widget.studentId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Application withdrawn. You can now submit a new one.'),
            backgroundColor: Color(0xFF1E3A3A),
          ),
        );
        setState(() {
          _existingApplication = null;
        });
        // Also clear the cached data so student doc is refreshed
        await _loadData();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _societyNameController.dispose();
    _descriptionController.dispose();
    _purposeController.dispose();
    _additionalInfoController.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────────────────────────────
  // BUILD
  // ──────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E3A3A),
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: const Text(
          'Create a Society',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _existingApplication != null
          ? _buildStatusView()
          : _buildForm(),
    );
  }

  // ─── Status view (pending or rejected) ──────────────────────────────
  Widget _buildStatusView() {
    final app = _existingApplication!;
    final status = (app['status'] ?? 'pending').toString();
    final isPending = status == 'pending';
    final isRejected = status == 'rejected';

    final statusColor = isPending
        ? const Color(0xFFF5A623)
        : isRejected
        ? Colors.red
        : const Color(0xFF2E7D32);
    final statusIcon = isPending
        ? Icons.hourglass_top_rounded
        : isRejected
        ? Icons.cancel_outlined
        : Icons.check_circle_outline;
    final statusLabel = isPending
        ? 'PENDING REVIEW'
        : isRejected
        ? 'REJECTED'
        : 'APPROVED';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Status banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: statusColor.withOpacity(0.4)),
            ),
            child: Column(
              children: [
                Icon(statusIcon, color: statusColor, size: 52),
                const SizedBox(height: 12),
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 1,
                  ),
                ),
                if (isPending) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Your society creation request is under review by the super admin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
                if (isRejected) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Your request was not approved. You may withdraw and reapply.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  if ((app['rejectionReason'] ?? '').toString().isNotEmpty) ...[
                  ],
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Application details card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR APPLICATION',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 16),
                _detailRow('Society Name', app['societyName'] ?? '-'),
                const Divider(height: 24),
                _detailRow('Description', app['description'] ?? '-'),
                const Divider(height: 24),
                _detailRow('Purpose', app['purpose'] ?? '-'),
                if ((app['additionalInfo'] ?? '').toString().isNotEmpty) ...[
                  const Divider(height: 24),
                  _detailRow(
                      'Additional Info', app['additionalInfo'] ?? '-'),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Withdraw button (only if pending or rejected)
          if (isPending || isRejected)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _withdrawApplication,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: _isSubmitting
                    ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Withdraw Application'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32)),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1E3A3A),
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  // ─── Application form ─────────────────────────────────────────────────
  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Intro card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A3A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.groups_rounded,
                        color: Color(0xFFF5A623), size: 26),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Start a Society',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text(
                            'Fill the form below. Super admin will review your request.',
                            style: TextStyle(
                                color: Colors.white60, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Pre-filled read-only student info
            if (_studentData != null) ...[
              _sectionLabel('YOUR DETAILS'),
              const SizedBox(height: 12),
              _readOnlyField(
                  Icons.person_outline, 'Name', _studentData!['name'] ?? ''),
              const SizedBox(height: 12),
              _readOnlyField(
                  Icons.email_outlined,
                  'Email',
                  FirebaseAuth.instance.currentUser?.email ?? ''),
              const SizedBox(height: 12),
              _readOnlyField(Icons.school_outlined, 'Department',
                  _studentData!['department'] ?? ''),
              const SizedBox(height: 28),
            ],

            _sectionLabel('SOCIETY DETAILS'),
            const SizedBox(height: 12),

            _buildTextField(
              controller: _societyNameController,
              label: 'Society Name *',
              hint: 'e.g. COMSATS Robotics Club',
              icon: Icons.badge_outlined,
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Society name is required' : null,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _descriptionController,
              label: 'Description *',
              hint: 'Briefly describe your society...',
              icon: Icons.description_outlined,
              maxLines: 3,
              validator: (v) =>
              (v == null || v.trim().length < 20)
                  ? 'Description must be at least 20 characters'
                  : null,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _purposeController,
              label: 'Purpose / Goals *',
              hint: 'What will this society achieve?',
              icon: Icons.flag_outlined,
              maxLines: 3,
              validator: (v) =>
              (v == null || v.trim().length < 20)
                  ? 'Purpose must be at least 20 characters'
                  : null,
            ),

            const SizedBox(height: 16),

            _buildTextField(
              controller: _additionalInfoController,
              label: 'Additional Information (optional)',
              hint: 'Planned activities, expected members, etc.',
              icon: Icons.info_outline,
              maxLines: 2,
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5A623),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32)),
                  textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                    : const Text('SUBMIT REQUEST'),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Your request will be reviewed by the super admin. You will be notified once a decision is made.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        letterSpacing: 1,
      ),
    );
  }

  Widget _readOnlyField(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E3A3A),
                      fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
          color: Color(0xFF1E3A3A), fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF1E3A3A), size: 20),
        alignLabelWithHint: maxLines > 1,
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
          const BorderSide(color: Color(0xFFF5A623), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
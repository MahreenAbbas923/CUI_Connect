import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import '../admin/society_dashboard.dart';

class SocietyAdminLoginScreen extends StatefulWidget {
  const SocietyAdminLoginScreen({super.key});

  @override
  State<SocietyAdminLoginScreen> createState() => _SocietyAdminLoginScreenState();
}

class _SocietyAdminLoginScreenState extends State<SocietyAdminLoginScreen> {
  String? _selectedSocietyId;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _errorMessage = '';

  void _login() {
    setState(() { _errorMessage = ''; });
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_selectedSocietyId == null || email.isEmpty || password.isEmpty) {
      setState(() { _errorMessage = 'Please fill all fields'; });
      return;
    }

    if (HardcodedData.societyAdminLogin(email, password)) {
      var society = HardcodedData.getSocietyByEmail(email);
      // Extra verification to ensure they selected the correct society dropdown matching their email
      if (society != null && society['id'] == _selectedSocietyId) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SocietyDashboardScreen(societyId: society['id']),
          ),
        );
      } else {
         setState(() { _errorMessage = 'Email does not match selected society'; });
      }
    } else {
      setState(() { _errorMessage = 'Invalid email or password'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF8B5CF6)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.admin_panel_settings_rounded, size: 64, color: Color(0xFF8B5CF6)),
              const SizedBox(height: 24),
              const Text(
                'Society Admin Portal',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
              ),
              const SizedBox(height: 8),
              const Text(
                'Manage your campus community with elegance and ease.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 48),
              if (_errorMessage.isNotEmpty) ...[
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'SELECT SOCIETY',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF8B5CF6).withOpacity(0.8)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedSocietyId,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                ),
                hint: const Text('Choose your organization'),
                items: HardcodedData.societies.map((society) {
                  return DropdownMenuItem<String>(
                    value: society['id'],
                    child: Text(society['name']),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() { _selectedSocietyId = val; });
                },
              ),
              const SizedBox(height: 24),
              Text(
                'ADMIN EMAIL',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF8B5CF6).withOpacity(0.8)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: '@ admin@campus.edu',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'PASSWORD',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF8B5CF6).withOpacity(0.8)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: '********',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _login,
                child: const Text('ADMIN LOGIN'),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  '← Back to Student Login',
                  style: TextStyle(color: Color(0xFF8B5CF6), fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

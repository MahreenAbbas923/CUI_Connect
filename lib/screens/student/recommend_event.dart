import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';

class RecommendEventScreen extends StatefulWidget {
  const RecommendEventScreen({super.key});

  @override
  State<RecommendEventScreen> createState() => _RecommendEventScreenState();
}

class _RecommendEventScreenState extends State<RecommendEventScreen> {
  String? _selectedSocietyId;
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  void _submit() {
    if (_selectedSocietyId == null || _titleController.text.isEmpty || _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }
    
    // In a real app we'd save this to a 'recommendations' table.
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recommendation submitted successfully!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommend Event', style: TextStyle(color: Color(0xFF1E1B2E))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Color(0xFF8B5CF6)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Have a great idea for an event? Let the societies know!',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _selectedSocietyId,
              decoration: const InputDecoration(labelText: 'Target Society'),
              hint: const Text('Select a society'),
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
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Event Idea Title'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Describe your idea...'),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('SUBMIT IDEA'),
            ),
          ],
        ),
      ),
    );
  }
}

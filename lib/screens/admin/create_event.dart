import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/hardcoded_data.dart';


class CreateEventScreen extends StatefulWidget {
  final String societyId;
  const CreateEventScreen({super.key, required this.societyId});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _venueController = TextEditingController();
  final _capacityController = TextEditingController();
  final _priceController = TextEditingController();
  
  String _selectedCategory = 'Technical';
  final List<String> _categories = ['Technical', 'Sports', 'Cultural', 'Religious', 'Workshop', 'Other'];

  void _createEvent() {
    if (_titleController.text.isEmpty || _descController.text.isEmpty || _dateController.text.isEmpty || 
        _timeController.text.isEmpty || _venueController.text.isEmpty || _capacityController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final societyInfo = HardcodedData.societies.firstWhere((s) => s["id"] == widget.societyId);
    
    final newEvent = {
      "id": DateTime.now().millisecondsSinceEpoch.toString(), // Pseudo-unique ID
      "title": _titleController.text.trim(),
      "societyId": widget.societyId,
      "societyName": societyInfo['name'],
      "description": _descController.text.trim(),
      "date": _dateController.text.trim(),
      "time": _timeController.text.trim(),
      "venue": _venueController.text.trim(),
      "capacity": int.tryParse(_capacityController.text.trim()) ?? 100,
      "registeredCount": 0,
      "ticketPrice": _priceController.text.trim().toLowerCase() == 'free' ? 'Free' : _priceController.text.trim(),
      "category": _selectedCategory,
    };

    HardcodedData.addEvent(newEvent);
    
    // Clear form
    _titleController.clear();
    _descController.clear();
    _dateController.clear();
    _timeController.clear();
    _venueController.clear();
    _capacityController.clear();
    _priceController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Event successfully created!')));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Create New Event',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Design an immersive experience for the campus community.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Event Title'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _dateController,
                    decoration: const InputDecoration(labelText: 'Date (e.g. Nov 12, 2026)', hintText: 'MMM DD, YYYY'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _timeController,
                    decoration: const InputDecoration(labelText: 'Time', hintText: 'HH:MM AM/PM'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _venueController,
              decoration: const InputDecoration(labelText: 'Venue', prefixIcon: Icon(Icons.location_on)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _capacityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Capacity'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) {
                      setState(() { _selectedCategory = val!; });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: 'Ticket Price (Type "Free" or amount)'),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _createEvent,
              child: const Text('CREATE EVENT'),
            ),
          ],
        ),
      ),
    );
  }
}

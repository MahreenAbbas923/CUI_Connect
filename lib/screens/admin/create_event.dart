import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/hardcoded_data.dart';
import '../../data/gemini_service.dart';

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
  bool _isGenerating = false;

  String _selectedCategory = 'Technical';
  final List<String> _categories = [
    'Technical', 'Sports', 'Cultural', 'Religious', 'Workshop', 'Other'
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E3A3A),
              onPrimary: Colors.white,
              secondary: Color(0xFFF5A623),
              onSecondary: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1E3A3A),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      final formatted =
          '${_monthName(picked.month)} ${picked.day}, ${picked.year}';
      _dateController.text = formatted;
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E3A3A),
              onPrimary: Colors.white,
              secondary: Color(0xFFF5A623),
              onSecondary: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1E3A3A),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      _timeController.text = picked.format(context);
    }
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  void _createEvent() async {
    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _dateController.text.isEmpty ||
        _timeController.text.isEmpty ||
        _venueController.text.isEmpty ||
        _capacityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final societyInfo = {"name": "Society", "id": widget.societyId};

    final newEvent = {
      "id": DateTime.now().millisecondsSinceEpoch.toString(),
      "title": _titleController.text.trim(),
      "societyId": widget.societyId,
      "societyName": societyInfo['name'],
      "description": _descController.text.trim(),
      "date": _dateController.text.trim(),
      "time": _timeController.text.trim(),
      "venue": _venueController.text.trim(),
      "capacity": int.tryParse(_capacityController.text.trim()) ?? 100,
      "registeredCount": 0,
      "category": _selectedCategory,
    };

    await HardcodedData.addEvent(newEvent);

    _titleController.clear();
    _descController.clear();
    _dateController.clear();
    _timeController.clear();
    _venueController.clear();
    _capacityController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Event successfully created!')),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Color(0xFF1E3A3A)),
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: const Color(0xFF1E3A3A), size: 20)
          : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFFF5A623), width: 2),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              // ── Header ────────────────────────────────────────────
              const Center(
                child: Icon(
                  Icons.add_circle_rounded,
                  size: 56,
                  color: Color(0xFF1E3A3A),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Create New Event',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A3A),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Design an experience for the campus community.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFF5A623),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Title ─────────────────────────────────────────────
              TextField(
                controller: _titleController,
                decoration: _fieldDecoration(
                  label: 'Event Title',
                  prefixIcon: Icons.title_rounded,
                ),
              ),
              const SizedBox(height: 16),

              // ── Description with AI button ──────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: _fieldDecoration(
                        label: 'Description',
                        prefixIcon: Icons.description_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Tooltip(
                    message: 'Generate with AI',
                    child: InkWell(
                      onTap: _isGenerating
                          ? null
                          : () async {
                              if (_titleController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please enter the event title first.'),
                                  ),
                                );
                                return;
                              }
                              setState(() => _isGenerating = true);
                              final result = await GeminiService.generateEventDescription(
                                title: _titleController.text.trim(),
                                category: _selectedCategory,
                                venue: _venueController.text.trim().isEmpty
                                    ? 'campus'
                                    : _venueController.text.trim(),
                              );
                              setState(() => _isGenerating = false);
                              if (result != null && !result.startsWith('ERROR:')) {
                                _descController.text = result.trim();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('AI Error: ${result ?? "No response"}'),
                                    backgroundColor: Colors.red,
                                    duration: const Duration(seconds: 8),
                                  ),
                                );
                              }
                            },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        width: 52,
                        height: 85,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1E3A3A), Color(0xFF2E7D52)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: _isGenerating
                            ? const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.auto_awesome, color: Color(0xFFF5A623), size: 20),
                                  SizedBox(height: 4),
                                  Text(
                                    'AI',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Date & Time ───────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: TextField(
                          controller: _dateController,
                          decoration: _fieldDecoration(
                            label: 'Date',
                            hint: 'Pick a date',
                            suffixIcon: const Icon(
                              Icons.calendar_today_rounded,
                              color: Color(0xFFF5A623),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickTime,
                      child: AbsorbPointer(
                        child: TextField(
                          controller: _timeController,
                          decoration: _fieldDecoration(
                            label: 'Time',
                            hint: 'Pick a time',
                            suffixIcon: const Icon(
                              Icons.access_time_rounded,
                              color: Color(0xFFF5A623),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Venue ─────────────────────────────────────────────
              TextField(
                controller: _venueController,
                decoration: _fieldDecoration(
                  label: 'Venue',
                  prefixIcon: Icons.location_on_outlined,
                ),
              ),
              const SizedBox(height: 16),

              // ── Capacity & Category ───────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: _fieldDecoration(
                        label: 'Capacity',
                        prefixIcon: Icons.people_outline_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: const TextStyle(color: Color(0xFF1E3A3A)),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(
                              color: Color(0xFFF5A623), width: 2),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedCategory = val!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 32),

              // ── Submit button ─────────────────────────────────────
              ElevatedButton(
                onPressed: _createEvent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5A623),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                child: const Text('CREATE EVENT'),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
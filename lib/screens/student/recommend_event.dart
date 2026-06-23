import 'package:flutter/material.dart';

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
    if (_selectedSocietyId == null ||
        _titleController.text.isEmpty ||
        _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recommendation submitted successfully!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Dark teal header ────────────────────────────────────
              Container(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E3A3A),
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                   // const SizedBox(height: 24),
                    // Container(
                    //   width: 56,
                    //   height: 56,
                    //   decoration: BoxDecoration(
                    //     color: const Color(0xFFF5A623),
                    //     borderRadius: BorderRadius.circular(18),
                    //   ),
                    //   // child: const Icon(
                    //   //   Icons.lightbulb_rounded,
                    //   //   color: Colors.white,
                    //   //   size: 28,
                    //   // ),
                    // ),
                    //const SizedBox(height: 16),
                    Center(
                      child: const Text(
                        'Recommend an Event',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: const Text(
                        'Have a great idea? Let the societies know!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFF5A623),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Form ────────────────────────────────────────────────
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),

                      // Society dropdown label
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Target Society',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A3A),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedSocietyId,
                        hint: Text(
                          'Select a society',
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.groups_outlined,
                            color: Color(0xFF1E3A3A),
                            size: 20,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: Color(0xFFF5A623),
                              width: 2,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem<String>(
                            value: '1',
                            child: Text('IEEE'),
                          ),
                          DropdownMenuItem<String>(
                            value: '2',
                            child: Text('ILC'),
                          ),
                          DropdownMenuItem<String>(
                            value: '3',
                            child: Text('Tech Society'),
                          ),
                          DropdownMenuItem<String>(
                            value: '4',
                            child: Text('Sports Club'),
                          ),
                          DropdownMenuItem<String>(
                            value: '5',
                            child: Text('Cultural Society'),
                          ),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedSocietyId = val;
                          });
                        },
                      ),

                      const SizedBox(height: 20),

                      // Title label
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Event Idea Title',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A3A),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          hintText: 'Enter your event title',
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          prefixIcon: const Icon(
                            Icons.event_outlined,
                            color: Color(0xFF1E3A3A),
                            size: 20,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: Color(0xFFF5A623),
                              width: 2,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Description label
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
                        child: Text(
                          'Describe Your Idea',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A3A),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      TextField(
                        controller: _descController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Tell us more about your idea...',
                          hintStyle: TextStyle(color: Colors.grey.shade400),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.all(20),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.grey.shade200),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: const BorderSide(
                              color: Color(0xFFF5A623),
                              width: 2,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Submit button
                      ElevatedButton(
                        onPressed: _submit,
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
                        child: const Text('SUBMIT IDEA'),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
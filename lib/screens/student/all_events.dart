import 'package:flutter/material.dart';
import '../../data/hardcoded_data.dart';
import '../../widgets/event_card.dart';
import '../../widgets/society_chip.dart';
import 'event_details.dart';

class AllEventsScreen extends StatefulWidget {
  final String studentId;
  const AllEventsScreen({super.key, required this.studentId});

  @override
  State<AllEventsScreen> createState() => _AllEventsScreenState();
}

class _AllEventsScreenState extends State<AllEventsScreen> {
  String _searchQuery = '';
  String _selectedSocietyId = 'All';

  late Future<List<Map<String, dynamic>>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _loadEvents() {
    _eventsFuture = HardcodedData.getAllEvents();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _eventsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F5F0),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final allEvents = snapshot.data ?? [];
        final filteredEvents = allEvents.where((event) {
          bool matchesSearch = event['title']
              .toString()
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
          bool matchesSociety =
              _selectedSocietyId == 'All' || event['societyId'] == _selectedSocietyId;
          return matchesSearch && matchesSociety;
        }).toList();

        return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // ── Header ────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Explore Events',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A3A),
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A3A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Color(0xFFF5A623),
                      size: 20,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Search field ──────────────────────────────────────────
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search events...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF1E3A3A),
                    size: 22,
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
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              ),

              const SizedBox(height: 16),

              // ── Society filter chips ──────────────────────────────────
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    SocietyChip(
                      societyName: 'All',
                      isSelected: _selectedSocietyId == 'All',
                      onTap: () => setState(() {
                        _selectedSocietyId = 'All';
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Results count ─────────────────────────────────────────
              Text(
                '${filteredEvents.length} event${filteredEvents.length == 1 ? '' : 's'} found',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 12),

              // ── Events list ───────────────────────────────────────────
              Expanded(
                child: filteredEvents.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.event_busy_rounded,
                        size: 56,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No events found.',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  itemCount: filteredEvents.length,
                  itemBuilder: (context, index) {
                    final event = filteredEvents[index];
                    return EventCard(
                      event: event,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EventDetailsScreen(
                              studentId: widget.studentId,
                              event: event,
                            ),
                          ),
                        ).then((_) {
                          setState(() {
                            _loadEvents();
                          });
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }
}
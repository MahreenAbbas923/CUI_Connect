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

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredEvents = HardcodedData.getAllEvents().where((event) {
      bool matchesSearch = event['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesSociety = _selectedSocietyId == 'All' || event['societyId'] == _selectedSocietyId;
      return matchesSearch && matchesSociety;
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Explore Events',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E1B2E)),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Filter events by name...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) {
                setState(() { _searchQuery = val; });
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  SocietyChip(
                    societyName: 'All',
                    isSelected: _selectedSocietyId == 'All',
                    onTap: () => setState(() { _selectedSocietyId = 'All'; }),
                  ),
                  ...HardcodedData.societies.map((society) => SocietyChip(
                    societyName: society['name'],
                    isSelected: _selectedSocietyId == society['id'],
                    onTap: () => setState(() { _selectedSocietyId = society['id']; }),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: filteredEvents.isEmpty
                  ? const Center(child: Text("No events found."))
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
                                 builder: (context) => EventDetailsScreen(studentId: widget.studentId, event: event),
                               )
                             ).then((_) => setState((){})); // refresh if registered
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

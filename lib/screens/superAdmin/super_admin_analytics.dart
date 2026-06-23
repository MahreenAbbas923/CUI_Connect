import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/firestore_service.dart';

class SuperAdminAnalyticsTab extends StatelessWidget {
  const SuperAdminAnalyticsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        FirestoreService.getAllSocietyApplications(),
        FirestoreService.getAllSocieties(),
        FirestoreService.getAllEvents(),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final apps = (snapshot.data?[0] as List<Map<String, dynamic>>?) ?? [];
        final societies = (snapshot.data?[1] as List<Map<String, dynamic>>?) ?? [];
        final events = (snapshot.data?[2] as List<Map<String, dynamic>>?) ?? [];

        final pending = apps.where((a) => a['status'] == 'pending').length;
        final rejected = apps.where((a) => a['status'] == 'rejected').length;
        final approved = societies.length;

        // Group events by society
        final Map<String, int> eventsPerSociety = {};
        for (var event in events) {
          final societyId = event['societyId'] as String?;
          if (societyId != null) {
            eventsPerSociety[societyId] = (eventsPerSociety[societyId] ?? 0) + 1;
          }
        }

        // Map society ID to name for display
        final Map<String, String> societyNames = {};
        for (var soc in societies) {
          societyNames[soc['id'] ?? ''] = soc['name'] ?? 'Unknown';
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Application Status Breakdown',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
              ),
              const SizedBox(height: 12),
              Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
                ),
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: [
                      PieChartSectionData(color: const Color(0xFFF5A623), value: pending.toDouble(), title: 'Pending ($pending)', radius: 50, titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                      PieChartSectionData(color: const Color(0xFF2E7D32), value: approved.toDouble(), title: 'Approved ($approved)', radius: 50, titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                      PieChartSectionData(color: Colors.red, value: rejected.toDouble(), title: 'Rejected ($rejected)', radius: 50, titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Events per Society',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
              ),
              const SizedBox(height: 12),
              Container(
                height: 300,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
                ),
                child: eventsPerSociety.isEmpty
                    ? const Center(child: Text('No events data available'))
                    : BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (eventsPerSociety.values.isEmpty ? 0 : eventsPerSociety.values.reduce((a, b) => a > b ? a : b).toDouble()) + 1,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (double value, TitleMeta meta) {
                                  final index = value.toInt();
                                  if (index >= 0 && index < eventsPerSociety.length) {
                                    final societyId = eventsPerSociety.keys.elementAt(index);
                                    final name = societyNames[societyId] ?? 'Unknown';
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        name.length > 8 ? '${name.substring(0, 6)}..' : name,
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                                reservedSize: 30,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: true, reservedSize: 30),
                            ),
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: eventsPerSociety.entries.map((entry) {
                            final index = eventsPerSociety.keys.toList().indexOf(entry.key);
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value.toDouble(),
                                  color: const Color(0xFF1E3A3A),
                                  width: 16,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Events by Category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A)),
              ),
              const SizedBox(height: 12),
              Container(
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
                ),
                child: Builder(
                  builder: (context) {
                    final Map<String, int> categoryCount = {};
                    for (var event in events) {
                      final cat = event['category'] ?? 'Other';
                      categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
                    }

                    if (categoryCount.isEmpty) {
                      return const Center(child: Text('No events data available'));
                    }

                    final colors = [
                      const Color(0xFF1E3A3A),
                      const Color(0xFFF5A623),
                      const Color(0xFF2E7D32),
                      Colors.red,
                      Colors.purple,
                      Colors.orange,
                    ];

                    return PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 30,
                        sections: categoryCount.entries.map((entry) {
                          final index = categoryCount.keys.toList().indexOf(entry.key);
                          final color = colors[index % colors.length];
                          return PieChartSectionData(
                            color: color,
                            value: entry.value.toDouble(),
                            title: '${entry.key}\n(${entry.value})',
                            radius: 60,
                            titleStyle: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

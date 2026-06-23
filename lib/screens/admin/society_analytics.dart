import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../data/hardcoded_data.dart';

class SocietyAnalyticsScreen extends StatefulWidget {
  final String societyId;
  const SocietyAnalyticsScreen({super.key, required this.societyId});

  @override
  State<SocietyAnalyticsScreen> createState() => _SocietyAnalyticsScreenState();
}

class _SocietyAnalyticsScreenState extends State<SocietyAnalyticsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _events = [];
  int _totalRegistrations = 0;
  double _avgUtilization = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final events = await HardcodedData.getEventsBySociety(widget.societyId);
      int totalReg = 0;
      double totalUtil = 0;
      
      for (var event in events) {
        final reg = event['registeredCount'] ?? 0;
        final cap = event['capacity'] ?? 1;
        totalReg += reg as int;
        totalUtil += (reg / cap);
      }

      setState(() {
        _events = events;
        _totalRegistrations = totalReg;
        _avgUtilization = events.isEmpty ? 0 : (totalUtil / events.length) * 100;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load analytics: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFC),
      appBar: AppBar(
        title: const Text('Analytics & Reports', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A3A))),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1E3A3A)),
            onPressed: _loadData,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A3A)))
          : _events.isEmpty
              ? _buildEmptyState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCards(),
                      const SizedBox(height: 24),
                      _buildSectionTitle('Registration Overview'),
                      const SizedBox(height: 12),
                      _buildBarChart(),
                      const SizedBox(height: 24),
                      _buildSectionTitle('Event Categories'),
                      const SizedBox(height: 12),
                      _buildPieChart(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No events found for analytics',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1E3A3A),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        _buildStatCard(
          label: 'Total Events',
          value: _events.length.toString(),
          color: const Color(0xFFE8F5E9),
          textColor: const Color(0xFF2E7D32),
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          label: 'Total Reg.',
          value: _totalRegistrations.toString(),
          color: const Color(0xFFFFF3E0),
          textColor: const Color(0xFFF5A623),
        ),
        const SizedBox(width: 12),
        _buildStatCard(
          label: 'Avg. Fill Rate',
          value: '${_avgUtilization.toStringAsFixed(1)}%',
          color: const Color(0xFFE3F2FD),
          textColor: const Color(0xFF1E88E5),
        ),
      ],
    );
  }

  Widget _buildStatCard({required String label, required String value, required Color color, required Color textColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.8), fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    // Limit to last 5 events for readability
    final displayEvents = _events.length > 5 ? _events.sublist(_events.length - 5) : _events;
    
    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: displayEvents.map((e) => (e['registeredCount'] as int).toDouble()).reduce((a, b) => a > b ? a : b) + 5,
          barTouchData: BarTouchData(enabled: true),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < displayEvents.length) {
                    String title = displayEvents[index]['title'] ?? '';
                    if (title.length > 6) title = '${title.substring(0, 4)}..';
                    return Text(title, style: const TextStyle(fontSize: 10));
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(displayEvents.length, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: (displayEvents[index]['registeredCount'] as int).toDouble(),
                  color: const Color(0xFF1E3A3A),
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                )
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    Map<String, int> categoryCount = {};
    for (var event in _events) {
      final cat = event['category'] ?? 'Other';
      categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
    }

    final List<Color> colors = [
      const Color(0xFF1E3A3A),
      const Color(0xFFF5A623),
      const Color(0xFF2E7D32),
      const Color(0xFF1E88E5),
      const Color(0xFFE91E63),
    ];

    int colorIndex = 0;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, spreadRadius: 2)],
      ),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: categoryCount.entries.map((entry) {
                  final color = colors[colorIndex % colors.length];
                  colorIndex++;
                  return PieChartSectionData(
                    color: color,
                    value: entry.value.toDouble(),
                    title: '${entry.value}',
                    radius: 50,
                    titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: categoryCount.entries.map((entry) {
              final color = colors[categoryCount.keys.toList().indexOf(entry.key) % colors.length];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(width: 12, height: 12, color: color),
                    const SizedBox(width: 8),
                    Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              );
            }).toList(),
          )
        ],
      ),
    );
  }
}

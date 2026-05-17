import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SpendDonutChart extends StatelessWidget {
  final Map<String, double> spendByChannel;

  const SpendDonutChart({super.key, required this.spendByChannel});

  @override
  Widget build(BuildContext context) {
    // Calculate the total so we can derive the percentages
    final total = spendByChannel.values.fold(0.0, (a, b) => a + b);

    return SizedBox(
      height: 150,
      child: Row(
        children: [
          Expanded(
            flex: 1,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0, // No gaps between sections
                centerSpaceRadius: 40, // Hollow center makes it a donut
                sections: _buildSections(total),
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildLegends(total),
            ),
          ),
        ],
      ),
    );
  }

  // Maps the Figma colors to the specific channels
  final Map<String, Color> _channelColors = const {
    'Search': Color(0xFF00E5FF), // Cyan
    'Social': Color(0xFF2979FF), // Blue
    'Display': Color(0xFFD500F9), // Purple
  };

  List<PieChartSectionData> _buildSections(double total) {
    return spendByChannel.entries.map((entry) {
      final percentage = total > 0 ? (entry.value / total) * 100 : 0.0;
      return PieChartSectionData(
        color: _channelColors[entry.key] ?? Colors.grey,
        value: percentage,
        title: '', // We hide titles on the chart itself for a cleaner look
        radius: 25, // Thickness of the donut ring
      );
    }).toList();
  }

  List<Widget> _buildLegends(double total) {
    List<Widget> items = [];
    var entries = spendByChannel.entries.toList();

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final percentage = total > 0 ? (entry.value / total) * 100 : 0.0;

      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Icon(Icons.circle,
                  color: _channelColors[entry.key] ?? Colors.grey, size: 12),
              const SizedBox(width: 8),
              Text(entry.key,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
              const Spacer(),
              Text('${percentage.toInt()}%',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );

      // Add a divider if it is not the last item
      if (i < entries.length - 1) {
        items
            .add(const Divider(color: Colors.white10, height: 1, thickness: 1));
      }
    }
    return items;
  }
}

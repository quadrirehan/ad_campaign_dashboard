import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/anomaly_provider.dart';
import '../models/anomaly.dart';
import '../core/utils/formatters.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anomalies = ref.watch(anomalyProvider);

    // Theme Helpers
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final cardColor = Theme.of(context).cardColor;
    final dividerColor = Theme.of(context).dividerColor;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Live Polling Status Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: dividerColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.sensors, color: Color(0xFF00E5FF)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Monitoring in real-time',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: textColor)),
                    const SizedBox(height: 4),
                    Text('Polling Ads API every 30 seconds',
                        style: TextStyle(color: subTextColor, fontSize: 12)),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.circle, color: Colors.green, size: 10),
                  const SizedBox(width: 4),
                  Text('Live',
                      style: TextStyle(
                          color: Colors.green[400],
                          fontWeight: FontWeight.bold)),
                ],
              )
            ],
          ),
        ),

        const SizedBox(height: 24),
        Text('Recent Anomalies',
            style: TextStyle(
                color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),

        if (anomalies.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                  'Listening for anomalies...\nNo alerts detected yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: subTextColor)),
            ),
          ),

        ...anomalies.map((anomaly) => _buildAnomalyCard(context, anomaly)),
      ],
    );
  }

  // UPDATED: Added context to access Theme properties
  Widget _buildAnomalyCard(BuildContext context, Anomaly anomaly) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey[600];

    final isSpike = anomaly.type.toLowerCase().contains('spike');
    final Color alertColor = isSpike ? Colors.redAccent : Colors.orangeAccent;
    final IconData alertIcon =
        isSpike ? Icons.trending_up : Icons.trending_down;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: alertColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(alertIcon, color: alertColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(anomaly.type,
                        style: TextStyle(
                            color: alertColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    Text(anomaly.campaignName,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: textColor)),
                    Text('Campaign',
                        style: TextStyle(color: subTextColor, fontSize: 12)),
                  ],
                ),
              ),
              Text(anomaly.timeAgo,
                  style: TextStyle(color: subTextColor, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            isSpike
                ? '${anomaly.type.split('_').first.toUpperCase()} is ${anomaly.percentageChange.abs()}% higher than usual'
                : '${anomaly.type.split('_').first.toUpperCase()} is ${anomaly.percentageChange.abs()}% lower than usual',
            style: TextStyle(color: textColor, fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildMetricBox(
                  context,
                  'Actual',
                  Formatters.formatCurrency(anomaly.actualValue),
                  alertColor,
                  alertIcon),
              const SizedBox(width: 8),
              _buildMetricBox(
                  context,
                  'Expected',
                  Formatters.formatCurrency(anomaly.expectedValue),
                  subTextColor!,
                  Icons.show_chart),
              const SizedBox(width: 8),
              _buildMetricBox(
                  context,
                  'Change',
                  '${anomaly.percentageChange > 0 ? '+' : ''}${anomaly.percentageChange}%',
                  alertColor,
                  alertIcon),
            ],
          )
        ],
      ),
    );
  }

  // UPDATED: Added context to access Theme properties
  Widget _buildMetricBox(BuildContext context, String label, String value,
      Color color, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final boxBgColor = isDark ? Colors.black26 : Colors.grey[100];

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
            color: boxBgColor, borderRadius: BorderRadius.circular(8)),
        child: Column(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: textColor)),
            Text(label,
                style: TextStyle(color: subTextColor, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
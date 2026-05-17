import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/campaign.dart';
import '../core/utils/formatters.dart';

class CampaignCard extends StatelessWidget {
  final Campaign campaign;

  const CampaignCard({super.key, required this.campaign});

  @override
  Widget build(BuildContext context) {
    final bool isActive = campaign.status.toLowerCase() == 'active';
    final Color statusColor = isActive ? Colors.green : Colors.orange;

    // Format the date to "02 Jan 2025"
    DateTime parsedDate =
        DateTime.tryParse(campaign.startDate) ?? DateTime.now();
    String formattedDate = DateFormat('dd MMM yyyy').format(parsedDate);
    String percentageText = '${(campaign.spendPercentage * 100).toInt()}%';

    // Theme Helpers
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final borderColor = Theme.of(context).dividerColor;
    final progressBgColor = isDark ? Colors.grey[800] : Colors.grey[300];

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/detail', arguments: campaign),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.campaign,
                      color: Color(0xFF00E5FF), size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(campaign.name,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(height: 4),
                      Text(campaign.objective,
                          style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFF00E5FF).withOpacity(0.8))),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, color: statusColor, size: 8),
                      const SizedBox(width: 4),
                      Text(campaign.status,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.more_horiz, color: subTextColor),
              ],
            ),
            const SizedBox(height: 20),
            Text('Total spend',
                style: TextStyle(color: subTextColor, fontSize: 12)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('${Formatters.formatCurrency(campaign.spend)} SAR ',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: textColor)),
                Text('/ ${Formatters.formatCurrency(campaign.budget)} SAR',
                    style: TextStyle(color: subTextColor, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: campaign.spendPercentage,
                    backgroundColor: progressBgColor,
                    color: const Color(0xFF00E5FF),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 12),
                Text(percentageText,
                    style: TextStyle(color: subTextColor, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildMetricCard(
                    context,
                    Icons.visibility_outlined,
                    Formatters.formatCompact(campaign.impressions),
                    'Impressions'),
                _buildMetricCard(context, Icons.ads_click,
                    Formatters.formatCompact(campaign.clicks), 'Clicks'),
                _buildMetricCard(context, Icons.trending_up,
                    Formatters.formatPercentage(campaign.ctr), 'CTR',
                    showInfo: true),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildFooterInfo(context, Icons.calendar_today, 'Start date',
                    formattedDate),
                _buildFooterInfo(context, Icons.track_changes, 'Audience',
                    campaign.audience),
                const SizedBox(width: 16),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
      BuildContext context, IconData icon, String value, String label,
      {bool showInfo = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF181818) : Colors.grey[50];
    final textColor = isDark ? Colors.white : Colors.black87;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF00E5FF), size: 18),
            const SizedBox(height: 8),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: textColor)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                if (showInfo) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.info_outline, color: Colors.grey[500], size: 11),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterInfo(
      BuildContext context, IconData icon, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Row(
      children: [
        Icon(icon, color: const Color(0xFF00E5FF), size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(color: Colors.grey[500], fontSize: 10)),
            Text(value,
                style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}
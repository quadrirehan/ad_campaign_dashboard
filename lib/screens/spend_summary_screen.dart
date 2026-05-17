import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/summary_provider.dart';
import '../widgets/custom_loader.dart';
import '../widgets/spend_donut_chart.dart';
import '../core/utils/formatters.dart';

class SpendSummaryScreen extends ConsumerWidget {
  const SpendSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(spendSummaryProvider);
    final selectedDays = ref.watch(dateRangeProvider);

    // Theme Helpers
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final cardColor = Theme.of(context).cardColor;
    final dividerColor = Theme.of(context).dividerColor;

    return summaryAsync.when(
      loading: () => const Center(child: CustomLoader(size: 60)),
      error: (err, stack) => Center(
          child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
      data: (summary) {
        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // KPI Card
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
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.trending_up, color: Colors.green),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Spend',
                          style: TextStyle(color: subTextColor, fontSize: 12)),
                      Text(
                          '${Formatters.formatCurrency(summary.totalSpend)} SAR',
                          style: TextStyle(
                              color: textColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Spend by channel Donut Chart
            Text('Spend by channel',
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: dividerColor),
              ),
              child: SpendDonutChart(spendByChannel: summary.spendByChannel),
            ),

            const SizedBox(height: 24),

            // Top 3 Campaigns List
            Text('Top 3 Campaigns by CTR',
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: dividerColor),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < summary.topCampaigns.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Row(
                        children: [
                          Text('${i + 1}',
                              style: const TextStyle(
                                  color: Color(0xFF00E5FF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00E5FF).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.campaign,
                                color: Color(0xFF00E5FF), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(summary.topCampaigns[i].name,
                                  style: TextStyle(
                                      color: textColor, fontSize: 14))),
                          Text(
                              Formatters.formatPercentage(
                                  summary.topCampaigns[i].ctr),
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold)),
                          const Icon(Icons.arrow_outward,
                              color: Colors.green, size: 16),
                        ],
                      ),
                    ),
                    if (i < summary.topCampaigns.length - 1)
                      Divider(color: dividerColor, height: 1, thickness: 1),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Interactive Date Range Picker
            Text('Date Range',
                style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildDateButton(context, ref, selectedDays, 7, 'Last 7 Days'),
                const SizedBox(width: 8),
                _buildDateButton(context, ref, selectedDays, 14, 'Last 14 Days'),
                const SizedBox(width: 8),
                _buildDateButton(context, ref, selectedDays, 30, 'Last 30 Days'),
              ],
            ),
          ],
        );
      },
    );
  }

  // UPDATED: Added context to access Theme properties
  Widget _buildDateButton(BuildContext context, WidgetRef ref,
      int currentSelection, int days, String label) {
    final isSelected = currentSelection == days;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => ref.read(dateRangeProvider.notifier).state = days,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border.all(
                color: isSelected
                    ? const Color(0xFF00E5FF)
                    : Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF00E5FF)
                    : (isDark ? Colors.grey[400] : Colors.grey[600]),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              )),
        ),
      ),
    );
  }
}
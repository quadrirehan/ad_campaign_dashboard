import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/campaign.dart';
import '../providers/forecast_provider.dart';
import '../widgets/ctr_forecast_chart.dart';
import '../widgets/custom_loader.dart';
import '../core/utils/formatters.dart';

class CampaignDetailScreen extends ConsumerWidget {
  const CampaignDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaign = ModalRoute.of(context)!.settings.arguments as Campaign;
    final forecastAsyncValue = ref.watch(forecastProvider(campaign.id));

    final bool isActive = campaign.status.toLowerCase() == 'active';
    final Color statusColor = isActive ? Colors.green : Colors.orange;

    // Theme Helpers
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = Theme.of(context).cardColor;
    final borderColor = Theme.of(context).dividerColor;
    final skeletonColor = isDark ? Colors.white10 : Colors.grey[300]!;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(campaign.name,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor)),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4)),
                  child: Row(
                    children: [
                      Icon(Icons.circle, color: statusColor, size: 8),
                      const SizedBox(width: 4),
                      Text(campaign.status,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: const Color(0xFF00E5FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4)),
                  child: Text(campaign.objective,
                      style: const TextStyle(
                          color: Color(0xFF00E5FF),
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            )
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today, color: textColor, size: 20),
            onPressed: () {},
          )
        ],
      ),
      body: forecastAsyncValue.when(
        loading: () => const Center(child: CustomLoader(size: 60)),
        error: (error, stack) => Center(
            child: Text('Error loading forecast: $error',
                style: const TextStyle(color: Colors.red))),
        data: (data) {
          final currentCtr =
              data.history.isNotEmpty ? data.history.last.ctr : 0.0;
          final predictedCtr =
              data.forecast.isNotEmpty ? data.forecast.last.predictedCtr : 0.0;
          final isIncreasing = predictedCtr > currentCtr;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Row(
                children: [
                  _buildSmallKpiCard(
                      context,
                      Icons.visibility_outlined,
                      Formatters.formatCompact(campaign.impressions),
                      'Impressions'),
                  _buildSmallKpiCard(context, Icons.ads_click,
                      Formatters.formatCompact(campaign.clicks), 'Clicks'),
                  _buildSmallKpiCard(context, Icons.trending_up,
                      Formatters.formatPercentage(campaign.ctr), 'CTR'),
                  _buildSmallKpiCard(
                      context,
                      Icons.account_balance_wallet,
                      '${Formatters.formatCompact(campaign.spend.toInt())} SAR',
                      'Total spend'),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text('CTR Performance & Forecast',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: textColor)),
                      const SizedBox(width: 8),
                      Icon(Icons.info_outline,
                          color: Colors.grey[500], size: 16),
                    ],
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      children: [
                        Text('30 Days',
                            style: TextStyle(fontSize: 12, color: textColor)),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down,
                            size: 16, color: Colors.grey),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                      width: 16, height: 2, color: const Color(0xFF00E5FF)),
                  const SizedBox(width: 4),
                  Text('Historical CTR',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  const SizedBox(width: 16),
                  Text('--',
                      style: TextStyle(
                          color: const Color(0xFF00E5FF).withOpacity(0.5),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2)),
                  const SizedBox(width: 4),
                  Text('Forecast CTR',
                      style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(
                    width: 40,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Text('CTR (%)',
                          style:
                              TextStyle(color: Colors.grey[500], fontSize: 11)),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            flex: 30,
                            child: _buildTopBorderSection(
                                context, 'Historical (30 Days)'),
                          ),
                          Container(height: 8, width: 1, color: borderColor),
                          Expanded(
                            flex: 7,
                            child: _buildTopBorderSection(
                                context, 'Forecast (7 Days)'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              CtrForecastChart(history: data.history, forecast: data.forecast),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Icon(isIncreasing ? Icons.trending_up : Icons.trending_down,
                        color: isIncreasing ? Colors.green : Colors.red,
                        size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Budget Recommendation',
                              style: TextStyle(
                                  color:
                                      isIncreasing ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            isIncreasing
                                ? 'CTR is predicted to increase. Consider increasing budget.'
                                : 'CTR is predicted to drop. Consider pausing.',
                            style: TextStyle(color: textColor, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(color: Colors.green),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('View Details',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text('States',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: [
                    _buildStateCard(
                      context,
                      title: 'Loading',
                      content: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                              width: double.infinity,
                              height: 8,
                              color: skeletonColor),
                          const SizedBox(height: 8),
                          Container(
                              width: 80, height: 8, color: skeletonColor),
                          const SizedBox(height: 24),
                          const CustomLoader(size: 24),
                          const SizedBox(height: 24),
                          Container(
                              width: double.infinity,
                              height: 8,
                              color: skeletonColor),
                          const SizedBox(height: 8),
                          Container(
                              width: 80, height: 8, color: skeletonColor),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    _buildStateCard(
                      context,
                      title: 'No data',
                      content: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withOpacity(0.05)
                                    : Colors.grey[200],
                                borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.inventory_2_outlined,
                                color: Colors.grey, size: 24),
                          ),
                          const SizedBox(height: 16),
                          Text('No data available',
                              style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('There is no data to\ndisplay for this period.',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    _buildStateCard(
                      context,
                      title: 'Error',
                      content: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.info_outline,
                                color: Colors.red, size: 24),
                          ),
                          const SizedBox(height: 16),
                          Text('Failed to load data',
                              style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          const SizedBox(height: 4),
                          Text('Something went wrong',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12),
                              textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          const Text('Retry',
                              style: TextStyle(
                                  color: Color(0xFF00E5FF),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopBorderSection(BuildContext context, String title) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(title, style: TextStyle(color: Colors.grey[500], fontSize: 10)),
        const SizedBox(height: 4),
        SizedBox(
          height: 12,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                    height: 1, color: Theme.of(context).dividerColor),
              ),
              Positioned(
                bottom: -5,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.keyboard_arrow_left,
                        color: Colors.grey[500], size: 12),
                    Icon(Icons.keyboard_arrow_right,
                        color: Colors.grey[500], size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSmallKpiCard(
      BuildContext context, IconData icon, String value, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Theme.of(context).dividerColor)),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF00E5FF), size: 14),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: textColor)),
            Text(label,
                style: TextStyle(color: Colors.grey[500], fontSize: 9),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildStateCard(BuildContext context,
      {required String title, required Widget content}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Container(
      width: 160,
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: textColor, fontWeight: FontWeight.bold, fontSize: 14)),
          const Spacer(),
          Center(child: content),
          const Spacer(),
        ],
      ),
    );
  }
}
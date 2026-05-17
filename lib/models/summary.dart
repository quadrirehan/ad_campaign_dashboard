import 'campaign.dart';

class SpendSummary {
  final double totalSpend;
  final Map<String, double> spendByChannel;
  final List<Campaign> topCampaigns;

  SpendSummary({
    required this.totalSpend,
    required this.spendByChannel,
    required this.topCampaigns,
  });

  factory SpendSummary.fromJson(Map<String, dynamic> json) {
    Map<String, double> channelData = {};

    // FIX 1: Explicitly checking the "by_channel" key from your API response
    final rawChannels = json['by_channel'] ?? json['spend_by_channel'];

    if (rawChannels is List) {
      for (var item in rawChannels) {
        if (item is Map) {
          final key = item['channel'] ?? 'Unknown';
          // Ensure capital letters for the chart (e.g., 'Search')
          final formattedKey =
              key.toString()[0].toUpperCase() + key.toString().substring(1);
          // Ultra-safe number parsing
          channelData[formattedKey] =
              double.tryParse(item['spend']?.toString() ?? '0') ?? 0.0;
        }
      }
    }

    List<Campaign> campaignsList = [];
    final rawCampaigns = json['top_campaigns'];
    if (rawCampaigns is List) {
      campaignsList = rawCampaigns.map((c) => Campaign.fromJson(c)).toList();
    }

    return SpendSummary(
      // Ultra-safe number parsing
      totalSpend:
          double.tryParse(json['total_spend']?.toString() ?? '0') ?? 0.0,
      spendByChannel: channelData,
      topCampaigns: campaignsList,
    );
  }
}

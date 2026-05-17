class Anomaly {
  final String id;
  final String campaignName;
  final String type;
  final String description;
  final double actualValue;
  final double expectedValue;
  final double percentageChange;
  final DateTime detectedAt;

  Anomaly({
    required this.id,
    required this.campaignName,
    required this.type,
    required this.description,
    required this.actualValue,
    required this.expectedValue,
    required this.percentageChange,
    required this.detectedAt,
  });

  // NEW: Dynamically calculates the time difference every time the UI rebuilds
  String get timeAgo {
    final difference = DateTime.now().difference(detectedAt);
    if (difference.inSeconds < 5) {
      return 'Just now';
    } else if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return '${difference.inHours}h ago';
    }
  }

  factory Anomaly.fromJson(Map<String, dynamic> json) {
    return Anomaly(
      // We use microseconds to guarantee a 100% unique ID for every single item in the stack
      id: json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      campaignName: json['campaign_name']?.toString() ??
          json['campaignName']?.toString() ??
          'Unknown Campaign',
      type: json['type']?.toString() ?? 'Unknown Alert',
      description: json['description']?.toString() ?? '',
      actualValue: double.tryParse(json['actual_value']?.toString() ??
              json['actualValue']?.toString() ??
              '0') ??
          0.0,
      expectedValue: double.tryParse(json['expected_value']?.toString() ??
              json['expectedValue']?.toString() ??
              '0') ??
          0.0,
      percentageChange: double.tryParse(json['percentage_change']?.toString() ??
              json['percentageChange']?.toString() ??
              '0') ??
          0.0,
      // Stamp it with the current device time the moment the JSON is parsed
      detectedAt: DateTime.now(),
    );
  }
}

// We also need a simple class for the live metrics snapshot sent to the ML API
class LiveSnapshot {
  final Map<String, dynamic> rawData;
  LiveSnapshot(this.rawData);
}

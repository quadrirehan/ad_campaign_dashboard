class Campaign {
  final String id;
  final String name;
  final String status;
  final String objective;
  final double spend;
  final double budget;
  final int impressions;
  final int clicks;
  final String startDate;
  final String audience;
  final double apiCtr;

  Campaign({
    required this.id,
    required this.name,
    required this.status,
    required this.objective,
    required this.spend,
    required this.budget,
    required this.impressions,
    required this.clicks,
    required this.startDate,
    required this.audience,
    required this.apiCtr,
  });

  double get ctr {
    if (apiCtr > 0) return apiCtr * 100;
    return impressions > 0 ? (clicks / impressions) * 100 : 0.0;
  }

  double get spendPercentage => budget > 0 ? spend / budget : 0.0;

  factory Campaign.fromJson(Map<String, dynamic> json) {
    // Safely extract the audience string
    String rawAudience = json['audience']?.toString() ?? '';

    // FIX: If it's completely blank, force our Figma fallback logic
    if (rawAudience.trim().isEmpty) {
      rawAudience = json['name'].toString().contains('Ramadan')
          ? 'Families, GCC'
          : 'All Users, KSA';
    }

    return Campaign(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Campaign',
      status: json['status']?.toString() ?? 'Paused',
      objective: json['objective']?.toString() ?? 'Conversion',
      spend: double.tryParse(json['spend']?.toString() ?? '0') ?? 0.0,
      budget: double.tryParse(json['budget']?.toString() ?? '0') ?? 0.0,
      impressions: int.tryParse(json['impressions']?.toString() ?? '0') ?? 0,
      clicks: int.tryParse(json['clicks']?.toString() ?? '0') ?? 0,
      startDate: json['start_date']?.toString() ?? '',
      audience: rawAudience, // <-- Using our corrected string
      apiCtr: double.tryParse(json['ctr']?.toString() ?? '0') ?? 0.0,
    );
  }
}

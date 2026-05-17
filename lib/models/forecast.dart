class DailyMetric {
  final String date;
  final double ctr;

  DailyMetric({required this.date, required this.ctr});

  factory DailyMetric.fromJson(Map<String, dynamic> json) {
    return DailyMetric(
      date: json['date'] ?? '',
      ctr: (json['ctr'] ?? 0).toDouble(),
    );
  }
}

class ForecastPoint {
  final String date;
  final double predictedCtr;
  final double lowerBound;
  final double upperBound;

  ForecastPoint({
    required this.date,
    required this.predictedCtr,
    required this.lowerBound,
    required this.upperBound,
  });

  factory ForecastPoint.fromJson(Map<String, dynamic> json) {
    return ForecastPoint(
      date: json['date'] ?? '',
      predictedCtr: (json['predicted_ctr'] ?? 0).toDouble(),
      lowerBound: (json['lower_bound'] ?? 0).toDouble(),
      upperBound: (json['upper_bound'] ?? 0).toDouble(),
    );
  }
}

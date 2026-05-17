import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/forecast.dart';
import 'campaign_provider.dart';

// A simple container class to hold both sets of data at once
class ForecastData {
  final List<DailyMetric> history;
  final List<ForecastPoint> forecast;

  ForecastData({required this.history, required this.forecast});
}

// We use FutureProvider.family so we can pass the specific campaign ID into it
final forecastProvider =
    FutureProvider.family<ForecastData, String>((ref, campaignId) async {
  final apiService = ref.read(apiServiceProvider);

  // Call 1: Get the history
  final history = await apiService.fetchCampaignHistory(campaignId);

  // Call 2: Send that history to get the forecast
  final forecast = await apiService.fetchForecast(history);

  // Return them bundled together for the UI
  return ForecastData(history: history, forecast: forecast);
});

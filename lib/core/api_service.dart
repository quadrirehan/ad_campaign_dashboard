import 'dart:convert'; // ADDED: Required to decode raw JSON strings
import 'package:dio/dio.dart';
import '../models/anomaly.dart';
import '../models/campaign.dart';
import '../models/forecast.dart';
import '../models/summary.dart';
import 'api_client.dart';

class ApiService {
  final ApiClient _apiClient = ApiClient();

  // Fetches the list of active/paused campaigns
  Future<List<Campaign>> fetchCampaigns() async {
    try {
      final response = await _apiClient.dio.get('/campaigns');

      // 1. Check if the API returned a raw String. If so, decode it manually.
      var responseData = response.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      // 2. Check for the wrapped Map format (which your terminal output shows it is)
      if (responseData is Map && responseData['campaigns'] != null) {
        List<dynamic> campaignsData = responseData['campaigns'];
        return campaignsData.map((json) => Campaign.fromJson(json)).toList();
      }
      // 3. Fallback for direct List format
      else if (responseData is List) {
        List<dynamic> campaignsData = responseData;
        return campaignsData.map((json) => Campaign.fromJson(json)).toList();
      }

      return [];
    } on DioException catch (e) {
      throw Exception('Failed to load campaigns: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // 1. Fetches the 30-day historical CTR data
  Future<List<DailyMetric>> fetchCampaignHistory(String campaignId) async {
    try {
      final response =
          await _apiClient.dio.get('/campaigns/$campaignId/history');

      var data = response.data;
      if (data is String) data = jsonDecode(data);

      if (data is Map && data['history'] != null) {
        return (data['history'] as List)
            .map((json) => DailyMetric.fromJson(json))
            .toList();
      } else if (data is List) {
        return data.map((json) => DailyMetric.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Failed to load history: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // 2. Sends the history to the ML endpoint to get the 7-day forecast
  Future<List<ForecastPoint>> fetchForecast(List<DailyMetric> history) async {
    try {
      // Formatting the POST body exactly as the specification demands
      final requestBody = {
        "history": history.map((m) => {"date": m.date, "ctr": m.ctr}).toList(),
        "horizon_days": 7
      };

      final response =
          await _apiClient.dio.post('/forecast/ctr', data: requestBody);

      var data = response.data;
      if (data is String) data = jsonDecode(data);

      if (data is Map && data['forecast'] != null) {
        return (data['forecast'] as List)
            .map((json) => ForecastPoint.fromJson(json))
            .toList();
      } else if (data is List) {
        return data.map((json) => ForecastPoint.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception('Failed to fetch forecast: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Fetches the aggregated spend summary (can take an optional date range)
  Future<SpendSummary> fetchSpendSummary({int days = 30}) async {
    try {
      // The spec mentions a date range picker re-fetches data.
      // We pass it as a query parameter.
      final response = await _apiClient.dio.get(
        '/campaigns/summary',
        queryParameters: {'days': days},
      );

      var data = response.data;
      if (data is String) data = jsonDecode(data);

      // Handle the nested { "summary": { ... } } structure
      if (data is Map && data['summary'] != null) {
        return SpendSummary.fromJson(data['summary']);
      }
      // Fallback if the API returns the object directly
      else if (data is Map) {
        return SpendSummary.fromJson(data as Map<String, dynamic>);
      }

      throw Exception('Invalid summary data format');
    } on DioException catch (e) {
      throw Exception('Failed to load summary: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // 1. Fetch the 30-second live metrics snapshot
  Future<LiveSnapshot> fetchLiveMetrics() async {
    try {
      final response = await _apiClient.dio.get('/campaigns/metrics/live');
      var data = response.data;
      if (data is String) data = jsonDecode(data);

      // We just pass the raw data object down the chain so the ML API can read it
      return LiveSnapshot(data as Map<String, dynamic>);
    } catch (e) {
      // For background polling, we don't want to throw hard errors that crash the loop
      return LiveSnapshot({});
    }
  }

  // 2. Send the snapshot to the ML endpoint and get anomalies back
  Future<List<Anomaly>> detectAnomalies(LiveSnapshot snapshot) async {
    try {
      // If the snapshot is empty (network blip), don't bother the ML API
      if (snapshot.rawData.isEmpty) return [];

      final response = await _apiClient.dio.post(
        '/anomaly/detect',
        data: snapshot.rawData,
      );

      var data = response.data;
      if (data is String) data = jsonDecode(data);

      // Robust parsing based on possible mock API shapes
      final rawAnomalies = data['anomalies'] ?? data['data'] ?? data;

      if (rawAnomalies is List) {
        return rawAnomalies.map((json) => Anomaly.fromJson(json)).toList();
      } else if (rawAnomalies is Map) {
        // Just in case it returns a single object instead of a list
        return [Anomaly.fromJson(rawAnomalies as Map<String, dynamic>)];
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/campaign.dart';
import '../core/api_service.dart';

// 1. Provide the ApiService globally
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

// 2. Create a FutureProvider to fetch the list of campaigns.
// This automatically handles the Loading, Error, and Data states for us!
final campaignsProvider = FutureProvider<List<Campaign>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  return await apiService.fetchCampaigns();
});

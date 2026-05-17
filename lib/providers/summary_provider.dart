import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/summary.dart';
import 'campaign_provider.dart';

// We use a StateProvider to hold the currently selected date range (default 30 days)
final dateRangeProvider = StateProvider<int>((ref) => 30);

// This provider watches both the API service AND the date range.
// Whenever the date range changes, this provider will automatically re-fetch the data!
final spendSummaryProvider = FutureProvider<SpendSummary>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  final days = ref.watch(dateRangeProvider);

  return await apiService.fetchSpendSummary(days: days);
});

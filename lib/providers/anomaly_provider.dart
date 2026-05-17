import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/anomaly.dart';
import 'campaign_provider.dart';
import '../core/utils/notification_service.dart';

// StateNotifier holds our list of anomalies and updates the UI automatically when new ones arrive
class AnomalyNotifier extends StateNotifier<List<Anomaly>> {
  final Ref ref;
  Timer? _timer;

  AnomalyNotifier(this.ref) : super([]) {
    _startPolling();
  }

  void _startPolling() {
    // 1. Do an immediate check when the screen is opened
    _checkForAnomalies();

    // 2. Set up the 30-second polling loop
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkForAnomalies();
    });
  }

  Future<void> _checkForAnomalies() async {
    try {
      final apiService = ref.read(apiServiceProvider);

      // Chain the API calls
      final snapshot = await apiService.fetchLiveMetrics();
      final newAnomalies = await apiService.detectAnomalies(snapshot);

      if (newAnomalies.isNotEmpty) {
        // Trigger a push notification for the first anomaly in the batch
        final alert = newAnomalies.first;
        NotificationService.showAnomalyAlert(
          '${alert.type}: ${alert.campaignName}',
          'Variance detected. Check dashboard for details.',
        );

        // Add the new anomalies to the top of our list
        state = [...newAnomalies, ...state];
      }
    } catch (e) {
      // In background polling, we silently ignore network blips so the loop doesn't crash
    }
  }

  @override
  void dispose() {
    _timer?.cancel(); // Prevent memory leaks when navigating away
    super.dispose();
  }
}

// The provider that exposes this logic to our UI
final anomalyProvider =
    StateNotifierProvider<AnomalyNotifier, List<Anomaly>>((ref) {
  return AnomalyNotifier(ref);
});

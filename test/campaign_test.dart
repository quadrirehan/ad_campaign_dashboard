import 'package:flutter_test/flutter_test.dart';
import 'package:ad_campaign_dashboard/models/campaign.dart'; // Update with your actual project name

void main() {
  group('Campaign Model Tests', () {
    test('fromJson parses standard valid data correctly', () {
      final Map<String, dynamic> mockJson = {
        "id": "123",
        "name": "Summer Sale",
        "status": "Active",
        "spend": 5000,
        "budget": 10000,
        "impressions": 150000,
        "clicks": 5000,
        "start_date": "2025-06-01",
        "audience": "All Users",
        "ctr": 0.033
      };

      final campaign = Campaign.fromJson(mockJson);

      expect(campaign.id, '123');
      expect(campaign.name, 'Summer Sale');
      expect(campaign.status, 'Active');
      expect(campaign.spend, 5000.0);
      expect(campaign.spendPercentage, 0.5); // 5000 / 10000
    });

    test('fromJson handles missing or null data gracefully with fallbacks', () {
      final Map<String, dynamic> badJson = {
        "id": "456",
        "name": "Ramadan Special",
        // Missing status
        "spend": "invalid_string", // Wrong type
        "budget": null, // Null value
        "audience": "", // Empty string
      };

      final campaign = Campaign.fromJson(badJson);

      expect(campaign.id, '456');
      expect(campaign.status, 'Paused'); // Fallback default
      expect(campaign.spend, 0.0); // Safe tryParse failure
      expect(campaign.budget, 0.0); // Null handling
      expect(campaign.audience, 'Families, GCC'); // Figma fallback logic based on "Ramadan"
    });
  });
}
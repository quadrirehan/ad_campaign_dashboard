import 'package:flutter_riverpod/flutter_riverpod.dart';

// Defaults to 0 (the first tab: Campaigns)
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);
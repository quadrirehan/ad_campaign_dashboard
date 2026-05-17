import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1. Create a provider to hold the SharedPreferences instance synchronously
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main.dart');
});

// 2. Create a Notifier that handles reading/writing to the local disk
class ThemeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferences prefs;

  ThemeNotifier(this.prefs) : super(_loadTheme(prefs));

  // Load the saved theme, or default to System
  static ThemeMode _loadTheme(SharedPreferences prefs) {
    final savedTheme = prefs.getString('theme_mode');
    if (savedTheme == 'light') return ThemeMode.light;
    if (savedTheme == 'dark') return ThemeMode.dark;
    return ThemeMode.system; // Default state!
  }

  // Update the UI state AND save the choice to local disk
  void setTheme(ThemeMode mode) {
    state = mode;
    prefs.setString('theme_mode', mode.name);
  }
}

// 3. Expose the notifier to the rest of the app
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeNotifier(prefs);
});
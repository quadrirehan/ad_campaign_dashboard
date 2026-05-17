import 'package:ad_campaign_dashboard/screens/main_layout_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/main_navigation.dart';
import 'screens/campaign_detail_screen.dart';
import 'core/utils/notification_service.dart';
import 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();
  
  await NotificationService.initialize();

  runApp(
    // ProviderScope is mandatory for Riverpod to work
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences)
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    return MaterialApp(
      title: 'Media Alacarte Dashboard',
      debugShowCheckedModeBanner: false,
      // Tell the app which mode to be in right now
      themeMode: themeMode,
      // --- LIGHT THEME DEFINITION ---
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        cardColor: Colors.white,
        dividerColor: Colors.grey[300],
      ),

      // --- DARK THEME DEFINITION (Matches your Figma UI) ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        cardColor: const Color(0xFF1E1E1E),
        dividerColor: Colors.white10,
      ),
      // The initial screen
      home: const MainLayoutScreen(),
      // Named Route configuration
      routes: {
        '/detail': (context) => const CampaignDetailScreen(),
      },
    );
  }
}

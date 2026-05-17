import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/nav_provider.dart';
import '../widgets/app_drawer.dart';

// Import your 4 tab screens here
import 'campaign_list_screen.dart';
import 'spend_summary_screen.dart';
import 'alerts_screen.dart';

class MainLayoutScreen extends ConsumerWidget {
  const MainLayoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the current tab index
    final currentIndex = ref.watch(bottomNavIndexProvider);

    // The titles for the global AppBar depending on the active tab
    final List<String> screenTitles = [
      'Campaign List',
      'Spend Summary',
      'Anomaly Alerts',
      'Profile',
    ];

    // The actual screens to display inside the body
    final List<Widget> screens = [
      const CampaignListScreen(),
      const SpendSummaryScreen(),
      const AlertsScreen(),
      const Center(child: Text('Profile (Coming Soon)')),
    ];

    return Scaffold(
      // 1. THE SINGLE GLOBAL DRAWER
      drawer: const AppDrawer(),

      // 2. THE SINGLE GLOBAL APPBAR
      appBar: AppBar(
        title: Text(screenTitles[currentIndex]),
        // Flutter automatically adds the hamburger icon here because we have a drawer!
      ),

      // 3. THE DYNAMIC BODY (Swaps based on the selected tab)
      body: screens[currentIndex],

      // 4. THE BOTTOM NAVIGATION BAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: const Color(0xFF00E5FF),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          // Update the Riverpod state when a tab is tapped
          ref.read(bottomNavIndexProvider.notifier).state = index;
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Campaigns'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Spend Summary'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
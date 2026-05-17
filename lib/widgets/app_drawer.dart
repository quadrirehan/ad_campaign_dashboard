import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the current theme state
    final currentTheme = ref.watch(themeProvider);

    return Drawer(
      // The background color will automatically adapt to the theme
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Icon(Icons.campaign, color: Color(0xFF00E5FF), size: 32),
                  SizedBox(width: 12),
                  Text(
                    'Ads Dashboard',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const Divider(),
            
            // --- Theme Toggle Tile ---
            ListTile(
              leading: const Icon(Icons.brightness_medium),
              title: const Text('App Theme'),
              trailing: DropdownButton<ThemeMode>(
                value: currentTheme,
                underline: const SizedBox(), // Removes the default line
                onChanged: (ThemeMode? newMode) {
                  if (newMode != null) {
                    // Update the global theme state
                    ref.read(themeProvider.notifier).setTheme(newMode);
                  }
                },
                items: const [
                  DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                  DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                  DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                ],
              ),
            ),
            
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Log Out', style: TextStyle(color: Colors.red)),
              onTap: () {
                // Future implementation
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final isDark = mode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                const ListTile(
                  title: Text('Appearance'),
                  subtitle: Text('Theme and display options'),
                  leading: Icon(Icons.palette),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: Text(isDark ? 'Dark theme enabled' : 'Light theme enabled'),
                  value: isDark,
                  onChanged: (v) => ref.read(themeModeProvider.notifier).toggle(v),
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                ),
              ],
            ),
          ),
          const Card(
            margin: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                ListTile(
                  title: Text('About'),
                  subtitle: Text('App information'),
                  leading: Icon(Icons.info),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Version'),
                  subtitle: Text('1.0.0'),
                  leading: Icon(Icons.code),
                ),
                ListTile(
                  title: Text('Habit Tracker'),
                  subtitle: Text('Build better habits, one day at a time'),
                  leading: Icon(Icons.track_changes),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
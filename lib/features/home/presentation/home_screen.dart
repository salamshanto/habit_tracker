import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/data/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final habits = ref.watch(habitsProvider);
    final favoriteQuotes = ref.watch(favoriteQuotesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ${user['displayName'] ?? 'User'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              ref.read(userProvider.notifier).setUser({});
              ref.read(habitsProvider.notifier).setHabits([]);
              ref.read(favoriteQuotesProvider.notifier).setQuotes([]);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Your Habits',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...habits.map((habit) {
            final completedToday = habit['completedToday'] ?? false;
            return Card(
              child: ListTile(
                title: Text(habit['title'] ?? ''),
                subtitle: Text('Streak: ${habit['currentStreak'] ?? 0}'),
                trailing: Checkbox(
                  value: completedToday,
                  onChanged: (val) async {
                    final habitId = habit['id'];
                    if (habitId == null) return;
                    final newVal = val ?? false;

                    await FirebaseFirestore.instance
                        .collection('users/${user['uid']}/habits')
                        .doc(habitId)
                        .update({
                      'completedToday': newVal,
                      'currentStreak': newVal
                          ? (habit['currentStreak'] ?? 0) + 1
                          : 0,
                      'completionHistory': FieldValue.arrayUnion(
                          [DateTime.now().toIso8601String()]),
                    });

                    final updatedHabits = habits.map((h) {
                      if (h['id'] == habitId) {
                        return {
                          ...h,
                          'completedToday': newVal,
                          'currentStreak': newVal
                              ? (h['currentStreak'] ?? 0) + 1
                              : 0,
                        };
                      }
                      return h;
                    }).toList();

                    ref.read(habitsProvider.notifier).setHabits(updatedHabits);
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          const Text('Favorite Quotes',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: PageView(
              children: favoriteQuotes.map((q) {
                final quoteId = q['id'] ?? '';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('"${q['text']}"',
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        Text('- ${q['author']}',
                            style: const TextStyle(
                                fontSize: 14, fontStyle: FontStyle.italic)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.copy),
                              onPressed: () {
                                Clipboard.setData(
                                    ClipboardData(text: q['text']));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Quote copied!')),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.favorite, color: Colors.red),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection(
                                    'users/${user['uid']}/favorites/quotes')
                                    .doc(quoteId)
                                    .delete();

                                final updatedQuotes = favoriteQuotes
                                    .where((item) => item['id'] != quoteId)
                                    .toList();
                                ref
                                    .read(favoriteQuotesProvider.notifier)
                                    .setQuotes(updatedQuotes);
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../domain/habit.dart';
import 'package:intl/intl.dart';
import '../../../widgets/progress_chart.dart';

class HabitDetailPage extends StatelessWidget {
  final Habit habit;
  const HabitDetailPage({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(habit.title)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Category: ${habit.category}', style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    Text('Frequency: ${habit.frequency.name}', style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    Text('Current Streak: ${habit.currentStreak} ${habit.frequency.name == 'daily' ? 'days' : 'weeks'}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.green)),
                    const SizedBox(height: 8),
                    Text('Created: ${DateFormat('MMM d, yyyy').format(habit.createdAt)}',
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Text('Total Completions: ${habit.completionDates.length}',
                        style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
            if (habit.notes != null && habit.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notes', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(habit.notes!, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            ProgressChart(habit: habit),
            const SizedBox(height: 16),
            if (habit.completionDates.isNotEmpty) ...[
              Text('Recent Completions', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Expanded(
                child: Card(
                  child: ListView.builder(
                    itemCount: habit.completionDates.length,
                    itemBuilder: (context, index) {
                      final date = habit.completionDates.reversed.toList()[index];
                      return ListTile(
                        leading: const Icon(Icons.check_circle, color: Colors.green),
                        title: Text(DateFormat('EEE, MMM d, yyyy').format(date)),
                        subtitle: Text(DateFormat('h:mm a').format(date)),
                      );
                    },
                  ),
                ),
              ),
            ] else ...[
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No completions yet. Start building your habit!'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
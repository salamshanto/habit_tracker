import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../features/habits/domain/habit.dart';
import '../core/utils.dart';

class ProgressChart extends StatelessWidget {
  final Habit habit;
  final int daysToShow;

  const ProgressChart({
    super.key,
    required this.habit,
    this.daysToShow = 7,
  });

  @override
  Widget build(BuildContext context) {
    final chartData = _generateChartData();
    
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progress (Last $daysToShow days)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 1,
                  barTouchData: BarTouchData(
                    enabled: false,
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final date = DateTime.now().subtract(Duration(days: daysToShow - 1 - value.toInt()));
                          return Text(
                            DateFormat('MMM d').format(date),
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value == 1 ? '✓' : '',
                            style: const TextStyle(fontSize: 12),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: false,
                  ),
                  barGroups: chartData.map((data) {
                    return BarChartGroupData(
                      x: data['day'],
                      barRods: [
                        BarChartRodData(
                          toY: data['completed'] ? 1.0 : 0.0,
                          color: data['completed'] ? Colors.green : Colors.grey[300],
                          width: 20,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLegendItem('Completed', Colors.green),
                _buildLegendItem('Missed', Colors.grey[300]!),
                Text(
                  'Streak: ${habit.currentStreak}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _generateChartData() {
    final List<Map<String, dynamic>> data = [];
    final today = DateTime.now();
    
    for (int i = daysToShow - 1; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dateOnlyValue = dateOnly(date);
      
      bool completed = false;
      if (habit.frequency == Frequency.daily) {
        completed = habit.completionDates.any((d) => dateOnly(d) == dateOnlyValue);
      } else {
        // For weekly habits, check if completed in this week
        final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        completed = habit.completionDates.any((d) {
          return d.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
                 d.isBefore(endOfWeek.add(const Duration(days: 1)));
        });
      }
      
      data.add({
        'day': daysToShow - 1 - i,
        'completed': completed,
      });
    }
    
    return data;
  }
}

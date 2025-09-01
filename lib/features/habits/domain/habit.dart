import 'package:cloud_firestore/cloud_firestore.dart';

enum Frequency { daily, weekly }

class Habit {
  final String id;
  final String title;
  final String category;
  final Frequency frequency;
  final DateTime createdAt;
  final int currentStreak;
  final List<DateTime> completionDates;
  final String? notes;

  Habit({
    required this.id,
    required this.title,
    required this.category,
    required this.frequency,
    required this.createdAt,
    required this.currentStreak,
    required this.completionDates,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'frequency': frequency.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'currentStreak': currentStreak,
      'completionDates': completionDates.map((d) => Timestamp.fromDate(d)).toList(),
      'notes': notes,
    };
  }

  factory Habit.fromDoc(String id, Map<String, dynamic> map) {
    return Habit(
      id: id,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? 'Others',
      frequency: (map['frequency'] as String?) == 'weekly' ? Frequency.weekly : Frequency.daily,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      completionDates: ((map['completionDates'] as List?) ?? [])
          .whereType<Timestamp>()
          .map((t) => t.toDate())
          .toList(),
      notes: map['notes'] as String?,
    );
  }
}
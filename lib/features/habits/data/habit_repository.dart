import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/auth/data/providers.dart';
import '../domain/habit.dart';
import '../../../core/utils.dart';

final habitRepositoryProvider = Provider((ref) {
  return HabitRepository(ref.watch(firestoreProvider));
});

class HabitRepository {
  final FirebaseFirestore _db;

  HabitRepository(this._db);

  CollectionReference<Map<String, dynamic>> _habitsCol(String uid) =>
      _db.collection('users').doc(uid).collection('habits');

  Stream<List<Habit>> watchHabits(String uid) {
    return _habitsCol(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Habit.fromDoc(d.id, d.data())).toList());
  }

  Future<void> createHabit(String uid, Habit habit) {
    return _habitsCol(uid).add(habit.toMap());
  }

  Future<void> updateHabit(String uid, Habit habit) {
    return _habitsCol(uid).doc(habit.id).update(habit.toMap());
  }

  Future<void> deleteHabit(String uid, String habitId) {
    return _habitsCol(uid).doc(habitId).delete();
  }

  Future<void> toggleCompletion(String uid, Habit habit, DateTime date) async {
    final d = dateOnly(date);
    final dates = [...habit.completionDates.map(dateOnly)];
    final exists = dates.any((x) => x == d);

    if (exists) {
      dates.removeWhere((x) => x == d);
    } else {
      dates.add(d);
    }

    final updatedStreak = _calculateStreak(habit.frequency, dates);
    await _habitsCol(uid).doc(habit.id).update({
      'completionDates': dates.map((e) => Timestamp.fromDate(e)).toList(),
      'currentStreak': updatedStreak,
    });
  }

  int _calculateStreak(Frequency freq, List<DateTime> dates) {
    if (dates.isEmpty) return 0;
    dates.sort();

    int streak = 0;
    DateTime cursor = dateOnly(DateTime.now());

    while (true) {
      final match = dates.any((d) {
        if (freq == Frequency.daily) {
          return d == cursor;
        } else {
          // weekly: check if any completion in the cursor's week (Mon-Sun)
          final startOfWeek = cursor.subtract(Duration(days: cursor.weekday - 1));
          final endOfWeek = startOfWeek.add(const Duration(days: 6));
          return d.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
              d.isBefore(endOfWeek.add(const Duration(days: 1)));
        }
      });

      if (!match) break;
      streak += 1;
      cursor = freq == Frequency.daily
          ? cursor.subtract(const Duration(days: 1))
          : cursor.subtract(const Duration(days: 7));
    }
    return streak;
  }
}
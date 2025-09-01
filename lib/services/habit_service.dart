import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit.dart';

class HabitService {
  final CollectionReference habitsRef =
  FirebaseFirestore.instance.collection('habits');

  Future<void> createHabit(Habit habit, String userId) async {
    await habitsRef
        .doc(userId)
        .collection('userHabits')
        .add(habit.toMap());
  }

  Future<List<Habit>> fetchHabits(String userId) async {
    final snapshot = await habitsRef
        .doc(userId)
        .collection('userHabits')
        .get();

    return snapshot.docs
        .map((doc) => Habit.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> markCompleted(String userId, String habitId, DateTime date) async {
    final docRef = habitsRef.doc(userId).collection('userHabits').doc(habitId);
    final doc = await docRef.get();
    final data = doc.data() as Map<String, dynamic>;
    final completedDates = List<String>.from(data['completedDates'] ?? []);
    completedDates.add(date.toIso8601String());
    await docRef.update({'completedDates': completedDates});
  }
}
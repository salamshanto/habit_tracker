import 'package:cloud_firestore/cloud_firestore.dart';

class Completion {
  final String id;
  final String habitId;
  final DateTime date;
  final String? notes;

  Completion({
    required this.id,
    required this.habitId,
    required this.date,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'habitId': habitId,
      'date': Timestamp.fromDate(date),
      'notes': notes,
    };
  }

  factory Completion.fromDoc(String id, Map<String, dynamic> map) {
    return Completion(
      id: id,
      habitId: map['habitId'] as String? ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'] as String?,
    );
  }
}
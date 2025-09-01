class Habit {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final List<DateTime> completedDates;

  Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.completedDates,
  });

  factory Habit.fromMap(Map<String, dynamic> data, String id) {
    return Habit(
      id: id,
      title: data['title'],
      description: data['description'],
      createdAt: DateTime.parse(data['createdAt']),
      completedDates: List<String>.from(data['completedDates'] ?? [])
          .map((d) => DateTime.parse(d))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'completedDates': completedDates.map((d) => d.toIso8601String()).toList(),
    };
  }
}
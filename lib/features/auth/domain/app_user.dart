import 'package:cloud_firestore/cloud_firestore.dart';

enum Gender { male, female, other, unknown }

class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final Gender gender;
  final DateTime? dob;
  final double? height;

  AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.gender = Gender.unknown,
    this.dob,
    this.height,
  });

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'gender': gender.name,
      'dob': dob != null ? Timestamp.fromDate(dob!) : null,
      'height': height,
    };
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      displayName: (map['displayName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      gender: _genderFrom(map['gender'] as String?),
      dob: (map['dob'] as Timestamp?)?.toDate(),
      height: (map['height'] as num?)?.toDouble(),
    );
  }

  static Gender _genderFrom(String? s) {
    switch (s) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      case 'other':
        return Gender.other;
      default:
        return Gender.unknown;
    }
  }

  AppUser copyWith({
    String? displayName,
    Gender? gender,
    DateTime? dob,
    double? height,
  }) {
    return AppUser(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      height: height ?? this.height,
    );
  }
}
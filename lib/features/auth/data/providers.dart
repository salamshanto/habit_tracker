import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_repository.dart';
import 'user_repository.dart';

// Firebase instances
final firebaseAuthProvider = Provider((_) => FirebaseAuth.instance);
final firestoreProvider = Provider((_) => FirebaseFirestore.instance);

// Auth repository
final authRepositoryProvider = Provider((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});

// User repository
final userRepositoryProvider = Provider((ref) {
  return UserRepository(ref.watch(firestoreProvider));
});

// Auth state
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

// Riverpod state for logged-in user
final userProvider = StateNotifierProvider<UserNotifier, Map<String, dynamic>>(
        (ref) => UserNotifier());

class UserNotifier extends StateNotifier<Map<String, dynamic>> {
  UserNotifier() : super({});

  void setUser(Map<String, dynamic> userData) => state = userData;
}

// Riverpod state for habits
final habitsProvider =
StateNotifierProvider<HabitsNotifier, List<Map<String, dynamic>>>(
        (ref) => HabitsNotifier());

class HabitsNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  HabitsNotifier() : super([]);

  void setHabits(List<Map<String, dynamic>> habits) => state = habits;
}

// Riverpod state for favorite quotes
final favoriteQuotesProvider =
StateNotifierProvider<FavoriteQuotesNotifier, List<Map<String, dynamic>>>(
        (ref) => FavoriteQuotesNotifier());

class FavoriteQuotesNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  FavoriteQuotesNotifier() : super([]);

  void setQuotes(List<Map<String, dynamic>> quotes) => state = quotes;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

final firebaseAuthProvider = Provider((_) => FirebaseAuth.instance);
final firebaseFirestoreProvider = Provider((_) => FirebaseFirestore.instance);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final authRepositoryProvider = Provider((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firebaseFirestoreProvider),
  );
});

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthRepository(this._auth, this._firestore);

  static const String _userSessionKey = 'user_session';
  static const String _rememberMeKey = 'remember_me';

  // Sign in and return user ID
  Future<String> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return cred.user!.uid;
  }

  // Register
  Future<UserCredential> register(String email, String password, Map<String, dynamic> extraData) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final uid = cred.user!.uid;

    // Save extra user data to Firestore
    await _firestore.collection('users').doc(uid).set(extraData);
    return cred;
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await _clearSession();
  }

  // Save user session
  Future<void> _saveSession(String userId, bool rememberMe) async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString(_userSessionKey, userId);
      await prefs.setBool(_rememberMeKey, true);
    } else {
      await prefs.remove(_userSessionKey);
      await prefs.setBool(_rememberMeKey, false);
    }
  }

  // Clear user session
  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userSessionKey);
    await prefs.remove(_rememberMeKey);
  }

  // Check if user session exists
  Future<String?> getStoredSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberMeKey) ?? false;
    if (rememberMe) {
      return prefs.getString(_userSessionKey);
    }
    return null;
  }

  // Fetch user profile
  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    return doc.data() ?? {};
  }

  // Fetch user habits
  Future<List<Map<String, dynamic>>> getUserHabits(String userId) async {
    final snapshot = await _firestore.collection('users/$userId/habits').get();
    return snapshot.docs.map((d) => d.data()).toList();
  }

  // Fetch favorite quotes
  Future<List<Map<String, dynamic>>> getUserFavoriteQuotes(String userId) async {
    final snapshot = await _firestore.collection('users/$userId/favorites/quotes').get();
    return snapshot.docs.map((d) => d.data()).toList();
  }

  Future<void> saveSession(String userId) async {}
}

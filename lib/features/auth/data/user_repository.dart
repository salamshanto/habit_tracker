import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/app_user.dart';
import '../../quotes/domain/quote.dart';

class UserRepository {
  final FirebaseFirestore _db;
  UserRepository(this._db);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Future<void> createUser(String uid, Map<String, dynamic> userData) async {
    await _userDoc(uid).set(userData, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>> getUserProfile(String uid) async {
    final doc = await _userDoc(uid).get();
    return doc.data() ?? {};
  }

  Future<List<Map<String, dynamic>>> getHabits(String uid) async {
    final snapshot = await _db.collection('users/$uid/habits').get();
    return snapshot.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  Future<List<Map<String, dynamic>>> getFavoriteQuotes(String uid) async {
    final snapshot =
    await _db.collection('users/$uid/favorites/quotes/items').get();
    return snapshot.docs
        .map((d) => {'id': d.id, 'text': d['text'], 'author': d['author']})
        .toList();
  }

  /// Update user profile
  Future<void> updateUser(String uid, AppUser updated) async {
    await _userDoc(uid).set(updated.toMap(), SetOptions(merge: true));
  }

  /// Add a quote to user's favorites
  Future<void> addFavoriteQuote(String uid, Quote q) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc('quotes')
        .collection('items')
        .doc(q.id)
        .set({'text': q.text, 'author': q.author});
  }

  /// Remove a quote from user's favorites
  Future<void> removeFavoriteQuote(String uid, String quoteId) async {
    await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc('quotes')
        .collection('items')
        .doc(quoteId)
        .delete();
  }

  /// Stream favorite quotes
  Stream<List<Quote>> watchFavoriteQuotes(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc('quotes')
        .collection('items')
        .snapshots()
        .map((snap) => snap.docs
        .map((d) => Quote(
      id: d.id,
      text: d['text'] as String? ?? '',
      author: d['author'] as String? ?? 'Unknown',
    ))
        .toList());
  }
}

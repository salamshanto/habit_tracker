import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/quote.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  final fs = FirebaseFirestore.instance;
  fs.settings = const Settings(persistenceEnabled: true);
  return fs;
});

final dioProvider = Provider(
      (_) => Dio(BaseOptions(connectTimeout: const Duration(seconds: 10))),
);

final quotesRepositoryProvider = Provider((ref) {
  return QuotesRepository(ref.watch(dioProvider), ref.watch(firestoreProvider));
});

class QuotesRepository {
  final Dio _dio;
  final FirebaseFirestore _db;

  QuotesRepository(this._dio, this._db);

  /// Fetch random quotes from API
  Future<List<Quote>> fetchRandom({int count = 5}) async {
    try {
      String url = 'https://zenquotes.io/api/quotes';

      // If running on web, use a CORS proxy
      if (kIsWeb) {
        url =
        'https://api.allorigins.win/raw?url=${Uri.encodeComponent(url)}';
      }

      final res = await _dio.get(url);

      final List data = res.data is List ? res.data : [];
      return data
          .map((m) => Quote(
        id: m['q'], // use quote text as ID if API doesn't give unique ID
        text: m['q'] as String,
        author: (m['a'] as String?) ?? 'Unknown',
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch quotes: $e');
    }
  }

  /// Firestore favorites collection
  CollectionReference<Map<String, dynamic>> _favCol(String uid) =>
      _db
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .doc('quotes')
          .collection('items');

  /// Watch favorite quotes stream
  Stream<List<Quote>> watchFavorites(String uid) {
    return _favCol(uid).snapshots().map((snap) => snap.docs
        .map((d) => Quote(
      id: d.id,
      text: d['text'] as String? ?? '',
      author: d['author'] as String? ?? 'Unknown',
    ))
        .toList());
  }

  /// Add a favorite quote
  Future<void> addFavorite(String uid, Quote q) async {
    await _favCol(uid).doc(q.id).set({'text': q.text, 'author': q.author});
  }

  /// Remove a favorite quote
  Future<void> removeFavorite(String uid, String id) async {
    await _favCol(uid).doc(id).delete();
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/destination_model.dart';

/// Handles all Firestore queries for the destinations collection.
/// Firestore's built-in offline persistence means these queries work
/// even when the device has no network connection.
class DestinationRemoteDataSource {
  const DestinationRemoteDataSource(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference get _col =>
      _firestore.collection(FirestorePaths.destinations);

  // ── All destinations (paginated) ─────────────────────────────────────────
  Future<List<DestinationModel>> getDestinations({
    int limit = 20,
    DocumentSnapshot? lastDoc,
  }) async {
    try {
      Query query = _col
          .where('status', isEqualTo: 'active')
          .orderBy('stats.averageRating', descending: true)
          .limit(limit);

      if (lastDoc != null) query = query.startAfterDocument(lastDoc);

      final snapshot = await query.get();
      return snapshot.docs.map(DestinationModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load destinations.');
    }
  }

  // ── Featured destinations ─────────────────────────────────────────────────
  Future<List<DestinationModel>> getFeaturedDestinations() async {
    try {
      final snapshot = await _col
          .where('status', isEqualTo: 'active')
          .where('stats.isFeatured', isEqualTo: true)
          .limit(5)
          .get();
      return snapshot.docs.map(DestinationModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load featured destinations.');
    }
  }

  // ── Trending destinations ────────────────────────────────────────────────
  Future<List<DestinationModel>> getTrendingDestinations() async {
    try {
      final snapshot = await _col
          .where('status', isEqualTo: 'active')
          .where('stats.isTrending', isEqualTo: true)
          .limit(10)
          .get();
      return snapshot.docs.map(DestinationModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load trending destinations.');
    }
  }

  // ── Single destination by ID ──────────────────────────────────────────────
  Future<DestinationModel> getDestinationById(String id) async {
    try {
      final doc = await _col.doc(id).get();
      if (!doc.exists) throw const DataException('Destination not found.');
      return DestinationModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load destination.');
    }
  }

  // ── Filter by category ───────────────────────────────────────────────────
  Future<List<DestinationModel>> getDestinationsByCategory(
      String category) async {
    try {
      final snapshot = await _col
          .where('status', isEqualTo: 'active')
          .where('categories', arrayContains: category)
          .orderBy('stats.averageRating', descending: true)
          .get();
      return snapshot.docs.map(DestinationModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to filter destinations.');
    }
  }
}

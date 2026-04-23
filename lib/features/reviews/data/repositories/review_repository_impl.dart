import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/shared_providers.dart';

/// Domain entity for a destination review.
class Review {
  const Review({
    required this.id,
    required this.userId,
    required this.destinationId,
    required this.authorName,
    required this.authorPhotoUrl,
    required this.overallRating,
    required this.title,
    required this.body,
    required this.travelType,
    required this.isVerified,
    required this.helpfulVotes,
    required this.createdAt,
    this.imageUrls = const [],
  });

  final String id;
  final String userId;
  final String destinationId;
  final String authorName;
  final String? authorPhotoUrl;
  final double overallRating;
  final String title;
  final String body;
  final String travelType;
  final bool isVerified;
  final int helpfulVotes;
  final DateTime createdAt;
  final List<String> imageUrls;
}

/// Handles Firestore read/write for the destination reviews sub-collection.
class ReviewRepository {
  const ReviewRepository(this._firestore);
  final _firestore;

  Future<List<Review>> getReviewsForDestination(String destinationId,
      {int limit = 10}) async {
    try {
      final snap = await _firestore
          .collection(FirestorePaths.reviews(destinationId))
          .where('status', isEqualTo: 'published')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snap.docs.map((doc) {
        final d = doc.data() as Map<String, dynamic>;
        final author = d['author'] as Map<String, dynamic>? ?? {};
        final rating = d['rating'] as Map<String, dynamic>? ?? {};
        return Review(
          id: doc.id,
          userId: d['userId'] as String? ?? '',
          destinationId: destinationId,
          authorName: author['displayName'] as String? ?? 'Anonymous',
          authorPhotoUrl: author['photoUrl'] as String?,
          overallRating: (rating['overall'] as num?)?.toDouble() ?? 0.0,
          title: d['title'] as String? ?? '',
          body: d['body'] as String? ?? '',
          travelType: d['tripType'] as String? ?? 'solo',
          isVerified: d['isVerifiedBooking'] as bool? ?? false,
          helpfulVotes: d['helpfulVotes'] as int? ?? 0,
          createdAt: d['createdAt'] != null
              ? (d['createdAt'] as Timestamp).toDate()
              : DateTime.now(),
          imageUrls: List<String>.from(d['imageUrls'] as List? ?? []),
        );
      }).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load reviews.');
    }
  }

  Future<void> submitReview({
    required String destinationId,
    required String userId,
    required String bookingId,
    required String authorName,
    required String? authorPhotoUrl,
    required double rating,
    required String title,
    required String body,
    required String tripType,
  }) async {
    try {
      final reviewRef = _firestore
          .collection(FirestorePaths.reviews(destinationId))
          .doc();

      await reviewRef.set({
        'reviewId': reviewRef.id,
        'userId': userId,
        'bookingId': bookingId,
        'destinationId': destinationId,
        'author': {
          'displayName': authorName,
          'photoUrl': authorPhotoUrl,
        },
        'rating': {
          'overall': rating,
        },
        'title': title,
        'body': body,
        'tripType': tripType,
        'helpfulVotes': 0,
        'isVerifiedBooking': true,
        'imageUrls': [],
        'status': 'published',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to submit review.');
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(ref.watch(firestoreProvider));
});

final reviewsForDestinationProvider =
    FutureProvider.family<List<Review>, String>((ref, destinationId) async {
  return ref
      .watch(reviewRepositoryProvider)
      .getReviewsForDestination(destinationId);
});

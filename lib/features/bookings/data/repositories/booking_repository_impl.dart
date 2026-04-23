import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/shared_providers.dart';
import '../../domain/entities/booking.dart';

/// Handles Firestore CRUD for the `/bookings` collection.
class BookingRepository {
  const BookingRepository(this._firestore);
  final _firestore;

  /// Creates a new booking document and returns its ID.
  Future<String> createBooking({
    required String userId,
    required String packageId,
    required String destinationId,
    required String packageTitle,
    required String destinationName,
    required String coverImageUrl,
    required DateTime checkIn,
    required DateTime checkOut,
    required int adults,
    required int children,
    required String leadName,
    required String leadEmail,
    required double pricePerPerson,
    required double grandTotal,
    String? specialRequests,
    String paymentStatus = 'pending',
    String? transactionId,
  }) async {
    try {
      final bookingId = const Uuid().v4();
      await _firestore.collection(FirestorePaths.bookings).doc(bookingId).set({
        'bookingId': bookingId,
        'userId': userId,
        'packageId': packageId,
        'destinationId': destinationId,
        'snapshot': {
          'packageTitle': packageTitle,
          'destinationName': destinationName,
          'coverImageUrl': coverImageUrl,
        },
        'travelDates': {
          'checkIn': Timestamp.fromDate(checkIn),
          'checkOut': Timestamp.fromDate(checkOut),
        },
        'travelers': {
          'adults': adults,
          'children': children,
          'totalCount': adults + children,
        },
        'leadTraveler': {
          'fullName': leadName,
          'email': leadEmail,
        },
        'pricing': {
          'pricePerPerson': pricePerPerson,
          'grandTotal': grandTotal,
          'currency': 'INR',
        },
        'payment': {
          'status': paymentStatus,
          'transactionId': transactionId,
        },
        'status': 'confirmed',
        'specialRequests': specialRequests,
        'hasReviewed': false,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return bookingId;
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to create booking.');
    }
  }

  /// Returns all bookings for the given user.
  Future<List<Booking>> getUserBookings(String userId) async {
    try {
      final snap = await _firestore
          .collection(FirestorePaths.bookings)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snap.docs.map(_parseBooking).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load bookings.');
    }
  }

  Future<Booking> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection(FirestorePaths.bookings).doc(bookingId).get();
      if (!doc.exists) throw const DataException('Booking not found.');
      return _parseBooking(doc);
    } catch (e) {
      throw DataException('Failed to load booking: $e');
    }
  }

  Booking _parseBooking(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final travelDates = d['travelDates'] as Map<String, dynamic>? ?? {};
    final snapshot = d['snapshot'] as Map<String, dynamic>? ?? {};
    final travelers = d['travelers'] as Map<String, dynamic>? ?? {};
    final lead = d['leadTraveler'] as Map<String, dynamic>? ?? {};
    final pricing = d['pricing'] as Map<String, dynamic>? ?? {};
    final payment = d['payment'] as Map<String, dynamic>? ?? {};

    return Booking(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      packageId: d['packageId'] as String? ?? '',
      destinationId: d['destinationId'] as String? ?? '',
      packageTitle: snapshot['packageTitle'] as String? ?? '',
      destinationName: snapshot['destinationName'] as String? ?? '',
      coverImageUrl: snapshot['coverImageUrl'] as String? ?? '',
      checkIn: (travelDates['checkIn'] as Timestamp).toDate(),
      checkOut: (travelDates['checkOut'] as Timestamp).toDate(),
      adults: travelers['adults'] as int? ?? 1,
      children: travelers['children'] as int? ?? 0,
      leadTravelerName: lead['fullName'] as String? ?? '',
      leadTravelerEmail: lead['email'] as String? ?? '',
      pricePerPerson:
          (pricing['pricePerPerson'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (pricing['grandTotal'] as num?)?.toDouble() ?? 0.0,
      currency: pricing['currency'] as String? ?? 'INR',
      status: BookingStatus.values.firstWhere(
        (s) => s.name == d['status'],
        orElse: () => BookingStatus.confirmed,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (s) => s.name == payment['status'],
        orElse: () => PaymentStatus.pending,
      ),
      transactionId: payment['transactionId'] as String?,
      specialRequests: d['specialRequests'] as String?,
      hasReviewed: d['hasReviewed'] as bool? ?? false,
      createdAt: d['createdAt'] != null
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

// ── Riverpod Providers ─────────────────────────────────────────────────────────

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(firestoreProvider));
});

final userBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, userId) async {
  return ref.watch(bookingRepositoryProvider).getUserBookings(userId);
});

final bookingByIdProvider =
    FutureProvider.family<Booking, String>((ref, bookingId) async {
  return ref.watch(bookingRepositoryProvider).getBookingById(bookingId);
});

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/firestore_paths.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/providers/shared_providers.dart';
import '../../domain/entities/travel_package.dart';

/// Parses a Firestore package document into a [TravelPackage] entity.
class PackageModel {
  static TravelPackage fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final pricing = d['pricing'] as Map<String, dynamic>? ?? {};
    final stats = d['stats'] as Map<String, dynamic>? ?? {};
    final rawItinerary = d['itinerary'] as List? ?? [];
    final rawDates = d['availableDates'] as List? ?? [];

    return TravelPackage(
      id: doc.id,
      destinationId: d['destinationId'] as String? ?? '',
      destinationName: d['destinationName'] as String? ?? '',
      title: d['title'] as String? ?? '',
      shortDescription: d['shortDescription'] as String? ?? '',
      coverImageUrl: d['coverImageUrl'] as String? ?? '',
      durationDays: d['durationDays'] as int? ?? 1,
      durationNights: d['durationNights'] as int? ?? 0,
      basePricePerPerson:
          (pricing['basePricePerPerson'] as num?)?.toDouble() ?? 0.0,
      finalPricePerPerson:
          (pricing['finalPricePerPerson'] as num?)?.toDouble() ?? 0.0,
      currency: pricing['currency'] as String? ?? 'INR',
      discountPercentage:
          (pricing['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      inclusions: List<String>.from(pricing['inclusions'] as List? ?? []),
      exclusions: List<String>.from(pricing['exclusions'] as List? ?? []),
      itinerary: rawItinerary.map((item) {
        final m = item as Map<String, dynamic>;
        return ItineraryDay(
          day: m['day'] as int? ?? 0,
          title: m['title'] as String? ?? '',
          description: m['description'] as String? ?? '',
          activities: List<String>.from(m['activities'] as List? ?? []),
        );
      }).toList(),
      availableDates: rawDates.map((item) {
        final m = item as Map<String, dynamic>;
        return AvailableDate(
          startDate: (m['startDate'] as Timestamp).toDate(),
          endDate: (m['endDate'] as Timestamp).toDate(),
          slotsTotal: m['slotsTotal'] as int? ?? 0,
          slotsAvailable: m['slotsAvailable'] as int? ?? 0,
        );
      }).toList(),
      averageRating: (stats['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (stats['reviewCount'] as num?)?.toInt() ?? 0,
      groupSizeMin: d['groupSizeMin'] as int? ?? 1,
      groupSizeMax: d['groupSizeMax'] as int? ?? 12,
    );
  }
}

/// Repository for reading travel packages from Firestore.
class PackageRepository {
  const PackageRepository(this._firestore);
  final FirebaseFirestore _firestore;

  Future<TravelPackage> getPackageById(String id) async {
    try {
      final doc = await _firestore
          .collection(FirestorePaths.packages)
          .doc(id)
          .get();
      if (!doc.exists) throw const DataException('Package not found.');
      return PackageModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load package.');
    }
  }

  Future<List<TravelPackage>> getPackagesByDestination(String destinationId) async {
    try {
      final snap = await _firestore
          .collection(FirestorePaths.packages)
          .where('destinationId', isEqualTo: destinationId)
          .get();
      return snap.docs.map((doc) => PackageModel.fromFirestore(doc)).toList();
    } on FirebaseException catch (e) {
      throw DataException(e.message ?? 'Failed to load packages.');
    }
  }
}

final packageRepositoryProvider = Provider<PackageRepository>((ref) {
  return PackageRepository(ref.watch(firestoreProvider));
});

final packageByIdProvider =
    FutureProvider.family<TravelPackage, String>((ref, id) async {
  return ref.watch(packageRepositoryProvider).getPackageById(id);
});

final packagesByDestinationProvider =
    FutureProvider.family<List<TravelPackage>, String>((ref, destinationId) async {
  return ref.watch(packageRepositoryProvider).getPackagesByDestination(destinationId);
});

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/destination.dart';

/// Data Transfer Object for the Firestore `/destinations/{id}` document.
class DestinationModel {
  const DestinationModel({
    required this.id,
    required this.name,
    required this.country,
    required this.continent,
    required this.description,
    required this.shortTagline,
    required this.categories,
    required this.tags,
    required this.coverImageUrl,
    required this.imageUrls,
    required this.latitude,
    required this.longitude,
    required this.averageRating,
    required this.reviewCount,
    required this.isFeatured,
    required this.isTrending,
    required this.packageIds,
  });

  final String id;
  final String name;
  final String country;
  final String continent;
  final String description;
  final String shortTagline;
  final List<String> categories;
  final List<String> tags;
  final String coverImageUrl;
  final List<String> imageUrls;
  final double latitude;
  final double longitude;
  final double averageRating;
  final int reviewCount;
  final bool isFeatured;
  final bool isTrending;
  final List<String> packageIds;

  // ── Firestore → Model ─────────────────────────────────────────────────────
  factory DestinationModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final location = d['location'] as Map<String, dynamic>? ?? {};
    final stats = d['stats'] as Map<String, dynamic>? ?? {};

    return DestinationModel(
      id: doc.id,
      name: d['name'] as String? ?? '',
      country: d['country'] as String? ?? '',
      continent: d['continent'] as String? ?? '',
      description: d['description'] as String? ?? '',
      shortTagline: d['shortTagline'] as String? ?? '',
      categories: List<String>.from(d['categories'] as List? ?? []),
      tags: List<String>.from(d['tags'] as List? ?? []),
      coverImageUrl: d['coverImageUrl'] as String? ?? '',
      imageUrls: List<String>.from(d['imageUrls'] as List? ?? []),
      latitude: (location['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (location['longitude'] as num?)?.toDouble() ?? 0.0,
      averageRating: (stats['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (stats['reviewCount'] as num?)?.toInt() ?? 0,
      isFeatured: stats['isFeatured'] as bool? ?? false,
      isTrending: stats['isTrending'] as bool? ?? false,
      packageIds: List<String>.from(d['packageIds'] as List? ?? []),
    );
  }

  // ── Model → Domain Entity ─────────────────────────────────────────────────
  Destination toEntity() => Destination(
        id: id,
        name: name,
        country: country,
        continent: continent,
        description: description,
        shortTagline: shortTagline,
        categories: categories,
        tags: tags,
        coverImageUrl: coverImageUrl,
        imageUrls: imageUrls,
        latitude: latitude,
        longitude: longitude,
        averageRating: averageRating,
        reviewCount: reviewCount,
        isFeatured: isFeatured,
        isTrending: isTrending,
        packageIds: packageIds,
      );
}

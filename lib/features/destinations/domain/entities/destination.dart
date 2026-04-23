import 'package:equatable/equatable.dart';

/// Domain entity for a travel destination.
/// Kept pure — no Firebase / JSON dependencies.
class Destination extends Equatable {
  const Destination({
    required this.id,
    required this.name,
    required this.country,
    required this.continent,
    required this.description,
    required this.shortTagline,
    required this.categories,
    required this.tags,
    required this.coverImageUrl,
    this.imageUrls = const [],
    required this.latitude,
    required this.longitude,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isTrending = false,
    this.packageIds = const [],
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

  @override
  List<Object?> get props => [id, name, country];
}

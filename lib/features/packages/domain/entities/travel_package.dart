import 'package:equatable/equatable.dart';

/// A day in a travel package itinerary.
class ItineraryDay extends Equatable {
  const ItineraryDay({
    required this.day,
    required this.title,
    required this.description,
    required this.activities,
  });
  final int day;
  final String title;
  final String description;
  final List<String> activities;

  @override
  List<Object?> get props => [day];
}

/// An available date slot for a travel package.
class AvailableDate extends Equatable {
  const AvailableDate({
    required this.startDate,
    required this.endDate,
    required this.slotsTotal,
    required this.slotsAvailable,
  });
  final DateTime startDate;
  final DateTime endDate;
  final int slotsTotal;
  final int slotsAvailable;

  bool get isSoldOut => slotsAvailable == 0;

  @override
  List<Object?> get props => [startDate, endDate];
}

/// Domain entity for a travel package.
class TravelPackage extends Equatable {
  const TravelPackage({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.title,
    required this.shortDescription,
    required this.coverImageUrl,
    required this.durationDays,
    required this.durationNights,
    required this.basePricePerPerson,
    required this.finalPricePerPerson,
    required this.currency,
    required this.discountPercentage,
    required this.inclusions,
    required this.exclusions,
    required this.itinerary,
    required this.availableDates,
    required this.averageRating,
    required this.reviewCount,
    this.groupSizeMin = 1,
    this.groupSizeMax = 12,
  });

  final String id;
  final String destinationId;
  final String destinationName;
  final String title;
  final String shortDescription;
  final String coverImageUrl;
  final int durationDays;
  final int durationNights;
  final double basePricePerPerson;
  final double finalPricePerPerson;
  final String currency;
  final double discountPercentage;
  final List<String> inclusions;
  final List<String> exclusions;
  final List<ItineraryDay> itinerary;
  final List<AvailableDate> availableDates;
  final double averageRating;
  final int reviewCount;
  final int groupSizeMin;
  final int groupSizeMax;

  @override
  List<Object?> get props => [id];
}

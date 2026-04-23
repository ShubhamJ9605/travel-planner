import 'package:equatable/equatable.dart';

enum BookingStatus { pending, confirmed, cancelled, completed }

enum PaymentStatus { pending, completed, failed, refunded }

/// Domain entity representing a travel booking.
class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.userId,
    required this.packageId,
    required this.destinationId,
    required this.packageTitle,
    required this.destinationName,
    required this.coverImageUrl,
    required this.checkIn,
    required this.checkOut,
    required this.adults,
    required this.children,
    required this.leadTravelerName,
    required this.leadTravelerEmail,
    required this.pricePerPerson,
    required this.grandTotal,
    required this.currency,
    required this.status,
    required this.paymentStatus,
    this.transactionId,
    this.specialRequests,
    this.hasReviewed = false,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String packageId;
  final String destinationId;
  final String packageTitle;
  final String destinationName;
  final String coverImageUrl;
  final DateTime checkIn;
  final DateTime checkOut;
  final int adults;
  final int children;
  final String leadTravelerName;
  final String leadTravelerEmail;
  final double pricePerPerson;
  final double grandTotal;
  final String currency;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final String? transactionId;
  final String? specialRequests;
  final bool hasReviewed;
  final DateTime createdAt;

  int get totalTravelers => adults + children;

  @override
  List<Object?> get props => [id];
}

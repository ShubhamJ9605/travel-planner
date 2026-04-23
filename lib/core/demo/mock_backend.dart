import 'dart:async';

import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

import '../../features/destinations/data/repositories/destination_repository_impl.dart';
import '../../features/destinations/domain/entities/destination.dart';

import '../../features/packages/data/models/package_model.dart';
import '../../features/packages/domain/entities/travel_package.dart';

import '../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../features/bookings/domain/entities/booking.dart';

import '../../features/reviews/data/repositories/review_repository_impl.dart';

// ── Auth ────────────────────────────────────────────────────────────────────
class MockAuthRepository implements AuthRepository {
  MockAuthRepository() {
    _currentUser = const AppUser(
      id: 'mock-user-id',
      email: 'traveler@demo.com',
      displayName: 'Demo Traveler',
      photoUrl: 'https://i.pravatar.cc/150?u=demo',
      savedDestinationIds: [],
    );
    Future.microtask(() => _controller.add(_currentUser));
  }

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    await Future.delayed(const Duration(seconds: 1));
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> signUp({required String email, required String password, required String displayName}) async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = _currentUser?.copyWith(displayName: displayName);
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _controller.add(null);
  }

  @override
  Future<void> updateDisplayName(String displayName) async {
    _currentUser = _currentUser?.copyWith(displayName: displayName);
    _controller.add(_currentUser);
  }

  @override
  Future<void> toggleSavedDestination(String destinationId, bool isSaved) async {
    if (_currentUser == null) return;
    final saved = List<String>.from(_currentUser!.savedDestinationIds);
    if (isSaved && !saved.contains(destinationId)) {
      saved.add(destinationId);
    } else {
      saved.remove(destinationId);
    }
    _currentUser = _currentUser!.copyWith(savedDestinationIds: saved);
    _controller.add(_currentUser);
  }
}

// ── Destinations ─────────────────────────────────────────────────────────────
class MockDestinationRepository implements DestinationRepositoryImpl {
  final List<Destination> _data = [
    const Destination(
      id: 'dest_001',
      name: 'Maldives Resort',
      country: 'Maldives',
      description: 'Experience crystal clear water and beautiful sunshine.',
      coverImageUrl: 'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=800&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1499793983690-e29da59ef1c2?w=800&q=80',
        'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=800&q=80'
      ],
      categories: ['Beach', 'Luxury', 'Honeymoon'],
      continent: 'Asia',
      shortTagline: 'Pure Island Perfection',
      tags: ['Beach', 'Romantic'],
      latitude: 3.2028,
      longitude: 73.2207,
      averageRating: 4.9,
      reviewCount: 342,
      isFeatured: true,
      isTrending: true,
      packageIds: ['pkg_1', 'pkg_2'],
    ),
    const Destination(
      id: 'dest_002',
      name: 'Swiss Alps',
      country: 'Switzerland',
      description: 'The best skiing and mountain views in the world.',
      coverImageUrl: 'https://images.unsplash.com/photo-1530122037265-a5f1f91d3b99?w=800&q=80',
      imageUrls: [],
      categories: ['Mountains', 'Adventure'],
      continent: 'Europe',
      shortTagline: 'Alpine Majesty',
      tags: ['Ski', 'Nature'],
      latitude: 46.5653,
      longitude: 7.9902,
      averageRating: 4.8,
      reviewCount: 156,
      isFeatured: true,
      isTrending: false,
      packageIds: ['pkg_3'],
    ),
    const Destination(
      id: 'dest_003',
      name: 'Kyoto Temples',
      country: 'Japan',
      description: 'Immerse yourself in deeply rooted traditions and beautiful shrines.',
      coverImageUrl: 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800&q=80',
      imageUrls: [],
      categories: ['City', 'Culture'],
      continent: 'Asia',
      shortTagline: 'Ancient Traditions',
      tags: ['Culture', 'Temples'],
      latitude: 35.0116,
      longitude: 135.7681,
      averageRating: 4.7,
      reviewCount: 421,
      isFeatured: false,
      isTrending: true,
      packageIds: ['pkg_4'],
    ),
  ];

  @override
  Future<List<Destination>> getDestinations({int limit = 20}) async => _data;

  @override
  Future<List<Destination>> getFeaturedDestinations() async => _data.where((d) => d.isFeatured).toList();

  @override
  Future<List<Destination>> getTrendingDestinations() async => _data.where((d) => d.isTrending).toList();

  @override
  Future<Destination> getDestinationById(String id) async => _data.firstWhere((d) => d.id == id);

  @override
  Future<List<Destination>> getDestinationsByCategory(String category) async =>
      _data.where((d) => d.categories.map((c) => c.toLowerCase()).contains(category.toLowerCase())).toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ── Packages ─────────────────────────────────────────────────────────────────
class MockPackageRepository implements PackageRepository {
  final List<TravelPackage> _data = [
    const TravelPackage(
      id: 'pkg_1',
      destinationId: 'dest_001',
      destinationName: 'Maldives Resort',
      title: 'Ocean Villa Gateway',
      shortDescription: '3 days of pure luxury on the ocean.',
      coverImageUrl: 'https://images.unsplash.com/photo-1439066615861-d1af74d74000?w=800&q=80',
      durationDays: 3,
      durationNights: 2,
      basePricePerPerson: 100000,
      finalPricePerPerson: 85000,
      currency: 'INR',
      discountPercentage: 15,
      inclusions: ['Flight', 'Hotel', 'Breakfast'],
      exclusions: ['Lunch', 'Dinner'],
      itinerary: [],
      availableDates: [],
      averageRating: 4.9,
      reviewCount: 42,
      groupSizeMin: 2,
      groupSizeMax: 4,
    ),
    const TravelPackage(
      id: 'pkg_3',
      destinationId: 'dest_002',
      destinationName: 'Swiss Alps',
      title: 'Ski the Alps',
      shortDescription: 'Unforgettable skiing experience.',
      coverImageUrl: 'https://images.unsplash.com/photo-1551524164-687a55dd1126?w=800&q=80',
      durationDays: 5,
      durationNights: 4,
      basePricePerPerson: 150000,
      finalPricePerPerson: 150000,
      currency: 'INR',
      discountPercentage: 0,
      inclusions: ['Hotel', 'Ski Pass'],
      exclusions: ['Flights'],
      itinerary: [],
      availableDates: [],
      averageRating: 4.6,
      reviewCount: 12,
      groupSizeMin: 1,
      groupSizeMax: 10,
    ),
  ];

  @override
  Future<TravelPackage> getPackageById(String id) async => _data.firstWhere((p) => p.id == id);

  @override
  Future<List<TravelPackage>> getPackagesByDestination(String destinationId) async =>
      _data.where((p) => p.destinationId == destinationId).toList();
      
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ── Bookings ─────────────────────────────────────────────────────────────────
class MockBookingRepository implements BookingRepository {
  final List<Booking> _bookings = [];

  @override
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
    final id = 'book_${DateTime.now().millisecondsSinceEpoch}';
    final booking = Booking(
      id: id,
      userId: userId,
      packageId: packageId,
      destinationId: destinationId,
      packageTitle: packageTitle,
      destinationName: destinationName,
      coverImageUrl: coverImageUrl,
      checkIn: checkIn,
      checkOut: checkOut,
      adults: adults,
      children: children,
      leadTravelerName: leadName,
      leadTravelerEmail: leadEmail,
      pricePerPerson: pricePerPerson,
      grandTotal: grandTotal,
      currency: 'INR',
      status: BookingStatus.confirmed,
      paymentStatus: paymentStatus == 'paid' ? PaymentStatus.completed : PaymentStatus.pending,
      transactionId: transactionId,
      specialRequests: specialRequests,
      hasReviewed: false,
      createdAt: DateTime.now(),
    );
    _bookings.insert(0, booking);
    return id;
  }

  @override
  Future<List<Booking>> getUserBookings(String userId) async =>
      _bookings.where((b) => b.userId == userId).toList();

  @override
  Future<Booking> getBookingById(String bookingId) async =>
      _bookings.firstWhere((b) => b.id == bookingId);
      
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// ── Reviews ──────────────────────────────────────────────────────────────────
class MockReviewRepository implements ReviewRepository {
  final List<Review> _reviews = [
    Review(
      id: 'rev_1',
      userId: 'test_user1',
      destinationId: 'dest_001',
      authorName: 'Alice',
      authorPhotoUrl: null,
      overallRating: 5.0,
      title: 'Amazing Trip!',
      body: 'I loved everything about this destination.',
      travelType: 'solo',
      isVerified: true,
      helpfulVotes: 4,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  @override
  Future<List<Review>> getReviewsForDestination(String destinationId, {int limit = 10}) async {
    return _reviews.where((r) => r.destinationId == destinationId).toList();
  }

  @override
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
    _reviews.insert(
      0,
      Review(
        id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        destinationId: destinationId,
        authorName: authorName,
        authorPhotoUrl: authorPhotoUrl,
        overallRating: rating,
        title: title,
        body: body,
        travelType: tripType,
        isVerified: true,
        helpfulVotes: 0,
        createdAt: DateTime.now(),
      ),
    );
  }
  
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/shared_providers.dart';
import '../../domain/entities/destination.dart';
import '../datasources/destination_remote_datasource.dart';

/// Concrete repository implementation for destinations.
class DestinationRepositoryImpl {
  const DestinationRepositoryImpl(this._dataSource);
  final DestinationRemoteDataSource _dataSource;

  Future<List<Destination>> getDestinations({int limit = 20}) async {
    final models = await _dataSource.getDestinations(limit: limit);
    return models.map((m) => m.toEntity()).toList();
  }

  Future<List<Destination>> getFeaturedDestinations() async {
    final models = await _dataSource.getFeaturedDestinations();
    return models.map((m) => m.toEntity()).toList();
  }

  Future<List<Destination>> getTrendingDestinations() async {
    final models = await _dataSource.getTrendingDestinations();
    return models.map((m) => m.toEntity()).toList();
  }

  Future<Destination> getDestinationById(String id) async {
    final model = await _dataSource.getDestinationById(id);
    return model.toEntity();
  }

  Future<List<Destination>> getDestinationsByCategory(String category) async {
    final models = await _dataSource.getDestinationsByCategory(category);
    return models.map((m) => m.toEntity()).toList();
  }
}

/// Riverpod provider for [DestinationRepositoryImpl].
final destinationRepositoryProvider = Provider<DestinationRepositoryImpl>((ref) {
  return DestinationRepositoryImpl(
    DestinationRemoteDataSource(ref.watch(firestoreProvider)),
  );
});

// ── Async Providers ───────────────────────────────────────────────────────────

/// All active destinations.
final destinationsProvider = FutureProvider<List<Destination>>((ref) async {
  return ref.watch(destinationRepositoryProvider).getDestinations();
});

/// Featured destinations for the home screen banner.
final featuredDestinationsProvider =
    FutureProvider<List<Destination>>((ref) async {
  return ref.watch(destinationRepositoryProvider).getFeaturedDestinations();
});

/// Trending destinations.
final trendingDestinationsProvider =
    FutureProvider<List<Destination>>((ref) async {
  return ref.watch(destinationRepositoryProvider).getTrendingDestinations();
});

/// Single destination by ID — family provider for the detail screen.
final destinationByIdProvider =
    FutureProvider.family<Destination, String>((ref, id) async {
  return ref.watch(destinationRepositoryProvider).getDestinationById(id);
});

/// Destinations filtered by category.
final destinationByCategoryProvider =
    FutureProvider.family<List<Destination>, String>((ref, category) async {
  return ref
      .watch(destinationRepositoryProvider)
      .getDestinationsByCategory(category);
});

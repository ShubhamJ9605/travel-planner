import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/theme.dart';
import '../../../../features/destinations/data/repositories/destination_repository_impl.dart';
import '../../../../features/destinations/domain/entities/destination.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_overlay.dart';

final _searchQueryProvider = StateProvider<String>((ref) => '');
final _selectedFilterProvider = StateProvider<String>((ref) => 'all');

/// Filterable, searchable grid of all destinations.
class DestinationListScreen extends ConsumerStatefulWidget {
  const DestinationListScreen({super.key});

  @override
  ConsumerState<DestinationListScreen> createState() =>
      _DestinationListScreenState();
}

class _DestinationListScreenState
    extends ConsumerState<DestinationListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinationsAsync = ref.watch(destinationsProvider);
    final searchQuery = ref.watch(_searchQueryProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Destinations',
                      style: Theme.of(context).textTheme.headlineLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Discover your next adventure',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            // ── Search bar ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search destinations...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppTheme.textSecondary),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            ref.read(_searchQueryProvider.notifier).state = '';
                          },
                        )
                      : null,
                ),
                onChanged: (v) =>
                    ref.read(_searchQueryProvider.notifier).state = v,
              ),
            ).animate().fadeIn(delay: 100.ms),

            // ── Destination Grid ────────────────────────────────────────────
            Expanded(
              child: destinationsAsync.when(
                loading: () => const ListLoadingOverlay(),
                error: (e, _) => ErrorView(
                  message: e.toString(),
                  onRetry: () => ref.invalidate(destinationsProvider),
                ),
                data: (destinations) {
                  // Client-side search filter.
                  final filtered = searchQuery.isEmpty
                      ? destinations
                      : destinations
                          .where((d) =>
                              d.name
                                  .toLowerCase()
                                  .contains(searchQuery.toLowerCase()) ||
                              d.country
                                  .toLowerCase()
                                  .contains(searchQuery.toLowerCase()))
                          .toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off_rounded,
                              size: 64, color: AppTheme.textSecondary),
                          const SizedBox(height: 16),
                          Text(
                            'No destinations found',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(20),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) =>
                        _DestinationGridCard(destination: filtered[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact grid card for the destination list screen.
class _DestinationGridCard extends StatelessWidget {
  const _DestinationGridCard({required this.destination});
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/destinations/${destination.id}'),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          boxShadow: AppTheme.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                destination.coverImageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppTheme.primaryColor.withOpacity(0.15),
                  child: const Icon(Icons.landscape_rounded,
                      color: AppTheme.primaryColor, size: 40),
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppTheme.cardOverlayGradient,
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.white70, size: 10),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            destination.country,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 10),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.star_rounded,
                            color: AppTheme.starColor, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          destination.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(
          begin: const Offset(0.95, 0.95),
          duration: 300.ms,
        );
  }
}

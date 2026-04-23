import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/config/theme.dart';
import '../../../../features/destinations/data/repositories/destination_repository_impl.dart';
import '../../../../features/destinations/domain/entities/destination.dart';
import '../../../../features/reviews/presentation/widgets/review_card.dart';
import '../../../../features/reviews/data/repositories/review_repository_impl.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/image_carousel.dart';

/// Comprehensive detail view for a destination.
/// Includes image carousel, info, map, reviews, and Book Now CTA.
class DestinationDetailScreen extends ConsumerWidget {
  const DestinationDetailScreen({super.key, required this.destinationId});
  final String destinationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destinationAsync = ref.watch(destinationByIdProvider(destinationId));
    final reviewsAsync = ref.watch(reviewsForDestinationProvider(destinationId));

    return Scaffold(
      body: destinationAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(destinationByIdProvider(destinationId)),
        ),
        data: (destination) => _DetailBody(
          destination: destination,
          reviewsAsync: reviewsAsync,
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.destination,
    required this.reviewsAsync,
  });

  final Destination destination;
  final AsyncValue reviewsAsync;

  @override
  Widget build(BuildContext context) {
    final imageUrls = destination.imageUrls.isNotEmpty
        ? destination.imageUrls
        : [destination.coverImageUrl];

    return Stack(
      children: [
        // ── Scrollable content ───────────────────────────────────────────────
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Image Carousel in SliverAppBar ─────────────────────────────
            SliverAppBar(
              expandedHeight: 340,
              pinned: true,
              backgroundColor: AppTheme.primaryColor,
              leading: Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black26,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: ImageCarousel(imageUrls: imageUrls, height: 340),
              ),
            ),

            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppTheme.radiusXL),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Title & Country ───────────────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  destination.name,
                                  style:
                                      Theme.of(context).textTheme.displayMedium,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_rounded,
                                        color: AppTheme.primaryColor, size: 16),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${destination.country}, ${destination.continent}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: AppTheme.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Rating
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              RatingBarIndicator(
                                rating: destination.averageRating,
                                itemBuilder: (_, __) => const Icon(
                                    Icons.star_rounded,
                                    color: AppTheme.starColor),
                                itemCount: 5,
                                itemSize: 20,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${destination.averageRating.toStringAsFixed(1)} (${destination.reviewCount} reviews)',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // ── Tags ──────────────────────────────────────────────
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: destination.tags
                            .take(5)
                            .map((tag) => Chip(
                                  label: Text(tag),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ))
                            .toList(),
                      ),

                      const SizedBox(height: 24),

                      // ── About ─────────────────────────────────────────────
                      Text(
                        'About',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        destination.description,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary,
                              height: 1.7,
                            ),
                      ),

                      const SizedBox(height: 32),

                      // ── Map ───────────────────────────────────────────────
                      Text(
                        'Location',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                        child: SizedBox(
                          height: 200,
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                destination.latitude,
                                destination.longitude,
                              ),
                              zoom: 12,
                            ),
                            markers: {
                              Marker(
                                markerId:
                                    MarkerId(destination.id),
                                position: LatLng(
                                  destination.latitude,
                                  destination.longitude,
                                ),
                                infoWindow: InfoWindow(
                                    title: destination.name),
                              ),
                            },
                            zoomControlsEnabled: false,
                            mapToolbarEnabled: false,
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── Reviews ───────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Reviews',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${destination.reviewCount} total',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      reviewsAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, _) =>
                            Text('Unable to load reviews: $e'),
                        data: (reviews) {
                          if (reviews == null || (reviews as List).isEmpty) {
                            return const Text(
                                'No reviews yet. Be the first!');
                          }
                          return Column(
                            children: (reviews)
                                .take(5)
                                .map((r) => ReviewCard(review: r))
                                .toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // ── Sticky Book Now button ─────────────────────────────────────────
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: AppButton(
              label: '✈️  View Packages',
              onPressed: () => context.push(
                  '/destinations/${destination.id}/packages'),
            ),
          ),
        ).animate().slideY(begin: 1.0, duration: 400.ms, delay: 300.ms),
      ],
    );
  }
}

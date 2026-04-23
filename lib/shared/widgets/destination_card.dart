import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/theme.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/destinations/domain/entities/destination.dart';

/// Card widget used across the Home and Destination List screens.
/// Shows destination image, name, country, and rating.
class DestinationCard extends ConsumerWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    this.isLarge = false,
  });

  final Destination destination;

  /// Large variant for the featured section on the Home screen.
  final bool isLarge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = isLarge ? 280.0 : 200.0;
    final width = isLarge ? 320.0 : 200.0;

    return GestureDetector(
      onTap: () => context.push(
        '/destinations/${destination.id}',
      ),
      child: Container(
        width: width,
        height: height,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          boxShadow: AppTheme.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Background image ─────────────────────────────────────────
              CachedNetworkImage(
                imageUrl: destination.coverImageUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  child: const Icon(Icons.image_not_supported, color: AppTheme.textSecondary),
                ),
              ),

              // ── Gradient overlay ─────────────────────────────────────────
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppTheme.cardOverlayGradient,
                ),
              ),

              // ── Content ──────────────────────────────────────────────────
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 12, color: Colors.white70),
                        const SizedBox(width: 2),
                        Text(
                          destination.country,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        RatingBarIndicator(
                          rating: destination.averageRating,
                          itemBuilder: (_, __) => const Icon(
                            Icons.star_rounded,
                            color: AppTheme.starColor,
                          ),
                          itemCount: 5,
                          itemSize: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          destination.averageRating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Trending badge ────────────────────────────────────────────
              if (destination.isTrending)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor,
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    ),
                    child: const Text(
                      '🔥 Trending',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

              // ── Favorite button ───────────────────────────────────────────
              Positioned(
                top: 8,
                left: 8,
                child: Builder(
                  builder: (context) {
                    final user = ref.watch(authStateProvider).valueOrNull;
                    if (user == null) return const SizedBox();
                    final isSaved = user.savedDestinationIds.contains(destination.id);
                    return IconButton(
                      icon: Icon(
                        isSaved ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                        color: isSaved ? AppTheme.accentColor : Colors.white,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black26, // Make icon visible on light images
                      ),
                      onPressed: () {
                        ref.read(authRepositoryProvider).toggleSavedDestination(destination.id, !isSaved);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.05, duration: 300.ms);
  }
}

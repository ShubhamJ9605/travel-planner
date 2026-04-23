import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/theme.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/destinations/data/repositories/destination_repository_impl.dart';
import '../../../../shared/widgets/destination_card.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_overlay.dart';

/// Categories displayed in the filter chip row.
const _categories = [
  {'id': 'all', 'label': '🌍 All', 'icon': Icons.public},
  {'id': 'beach', 'label': '🏖️ Beach'},
  {'id': 'mountains', 'label': '🏔️ Mountains'},
  {'id': 'culture', 'label': '🏛️ Culture'},
  {'id': 'adventure', 'label': '🧗 Adventure'},
  {'id': 'romantic', 'label': '💑 Romantic'},
  {'id': 'wildlife', 'label': '🦁 Wildlife'},
];

final _selectedCategoryProvider = StateProvider<String>((ref) => 'all');

/// Home dashboard screen — personalized recommendations, featured banner,
/// category chips, and trending destinations grid.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final featuredAsync = ref.watch(featuredDestinationsProvider);
    final selectedCategory = ref.watch(_selectedCategoryProvider);
    
    final destinationsAsync = selectedCategory == 'all'
        ? ref.watch(trendingDestinationsProvider)
        : ref.watch(destinationByCategoryProvider(selectedCategory));

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── App bar ──────────────────────────────────────────────────────
          SliverAppBar(
            floating: true,
            pinned: false,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            expandedHeight: 0,
            flexibleSpace: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Good ${_greeting()} 👋',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          user?.displayName ?? 'Traveller',
                          style:
                              Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ).animate().fadeIn(duration: 500.ms),
                    const Spacer(),
                    // Avatar
                    GestureDetector(
                      onTap: () => context.go('/profile'),
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        backgroundImage: user?.photoUrl != null
                            ? CachedNetworkImageProvider(user!.photoUrl!)
                            : null,
                        child: user?.photoUrl == null
                            ? const Icon(Icons.person_rounded,
                                color: AppTheme.primaryColor)
                            : null,
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Search bar ────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GestureDetector(
                    onTap: () => context.go('/destinations'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).inputDecorationTheme.fillColor,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded,
                              color: AppTheme.textSecondary, size: 22),
                          const SizedBox(width: 12),
                          Text(
                            'Search destinations...',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 100.ms),

                const SizedBox(height: 28),

                // ── Featured Banner ───────────────────────────────────────
                const _SectionHeader(title: '✨ Featured'),
                const SizedBox(height: 16),
                featuredAsync.when(
                  loading: () => const SizedBox(
                    height: 280,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => ErrorView(
                    message: e.toString(),
                    onRetry: () =>
                        ref.invalidate(featuredDestinationsProvider),
                  ),
                  data: (destinations) {
                    if (destinations.isEmpty) return const SizedBox();
                    return SizedBox(
                      height: 280,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: destinations.length,
                        itemBuilder: (_, i) => DestinationCard(
                          destination: destinations[i],
                          isLarge: true,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // ── Category Chips ────────────────────────────────────────
                const _SectionHeader(title: '🗂️ Explore by'),
                const SizedBox(height: 12),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final cat = _categories[i];
                      final isSelected = selectedCategory == cat['id'];
                      return FilterChip(
                        label: Text(cat['label'] as String),
                        selected: isSelected,
                        onSelected: (_) => ref
                            .read(_selectedCategoryProvider.notifier)
                            .state = cat['id'] as String,
                        selectedColor: AppTheme.primaryColor,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 28),

                // ── Trending Destinations ─────────────────────────────────
                _SectionHeader(
                  title: '🔥 Trending',
                  onSeeAll: () => context.go('/destinations'),
                ),
                const SizedBox(height: 16),
                destinationsAsync.when(
                  loading: () => const LoadingOverlay(),
                  error: (e, _) => ErrorView(
                    message: e.toString(),
                    onRetry: () => selectedCategory == 'all'
                        ? ref.invalidate(trendingDestinationsProvider)
                        : ref.invalidate(destinationByCategoryProvider(selectedCategory)),
                  ),
                  data: (destinations) {
                    if (destinations.isEmpty) {
                      return const Center(
                          child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No trending destinations right now.'),
                      ));
                    }
                    return SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: destinations.length,
                        itemBuilder: (_, i) => DestinationCard(
                          destination: destinations[i],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onSeeAll});
  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: Text(
                'See All',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
        ],
      ),
    );
  }
}

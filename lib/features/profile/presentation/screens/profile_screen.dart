import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/theme.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../../../features/bookings/domain/entities/booking.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/destination_card.dart';
import '../../../destinations/data/repositories/destination_repository_impl.dart';
import '../../../reviews/presentation/screens/write_review_screen.dart';

/// User profile screen — avatar, stats, booking history, sign-out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);

    return userAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(message: e.toString(), onRetry: () {}),
      data: (user) {
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final bookingsAsync = ref.watch(userBookingsProvider(user.id));

        return Scaffold(
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Profile header ──────────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.heroGradient,
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 24),
                          // Avatar
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: Colors.white24,
                            backgroundImage: user.photoUrl != null
                                ? CachedNetworkImageProvider(user.photoUrl!)
                                : null,
                            child: user.photoUrl == null
                                ? Text(
                                    user.displayName?.isNotEmpty == true
                                        ? user.displayName![0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  )
                                : null,
                          ).animate().scale(duration: 500.ms),

                          const SizedBox(height: 12),
                          Text(
                            user.displayName ?? 'Traveller',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: Colors.white),
                          ).animate().fadeIn(delay: 200.ms),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                          ).animate().fadeIn(delay: 300.ms),

                          const SizedBox(height: 16),

                          // Saved destinations badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius:
                                  BorderRadius.circular(AppTheme.radiusLarge),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.bookmark_rounded,
                                    color: Colors.white, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '${user.savedDestinationIds.length} Saved',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 13),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(delay: 400.ms),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Booking History ─────────────────────────────────
                      Text('My Bookings',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 16),
                      bookingsAsync.when(
                        loading: () => const Center(
                            child: CircularProgressIndicator()),
                        error: (e, _) => ErrorView(
                          message: e.toString(),
                          onRetry: () =>
                              ref.invalidate(userBookingsProvider(user.id)),
                        ),
                        data: (bookings) {
                          if (bookings.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  children: [
                                    const Icon(Icons.luggage_rounded,
                                        size: 64,
                                        color: AppTheme.textSecondary),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No bookings yet',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Your travel history will appear here.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              color: AppTheme.textSecondary),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 24),
                                    AppButton(
                                      label: 'Explore Destinations',
                                      onPressed: () =>
                                          context.go('/destinations'),
                                      width: 200,
                                      variant: AppButtonVariant.secondary,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: bookings
                                .map((b) => _BookingTile(booking: b))
                                .toList(),
                          );
                        },
                      ),

                      const SizedBox(height: 32),
                      const Divider(),
                      const SizedBox(height: 16),

                      Text('Saved Destinations',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 16),
                      if (user.savedDestinationIds.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 24),
                          child: Text('No saved destinations.'),
                        )
                      else
                        SizedBox(
                          height: 200,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: user.savedDestinationIds.length,
                            itemBuilder: (context, index) {
                              final destId = user.savedDestinationIds[index];
                              final destAsync = ref.watch(destinationByIdProvider(destId));
                              return destAsync.when(
                                loading: () => const SizedBox(width: 150, child: Center(child: CircularProgressIndicator())),
                                error: (_, __) => const SizedBox(),
                                data: (dest) => DestinationCard(destination: dest),
                              );
                            },
                          ),
                        ),

                      const SizedBox(height: 32),
                      const Divider(),
                      const SizedBox(height: 16),

                      // ── Settings ─────────────────────────────────────────
                      Text('Settings',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      _SettingTile(
                        icon: Icons.person_outline_rounded,
                        label: 'Edit Profile',
                        onTap: () => _showEditProfileDialog(context, ref, user.displayName ?? ''),
                      ),
                      _SettingTile(
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        onTap: () {},
                      ),
                      _SettingTile(
                        icon: Icons.privacy_tip_outlined,
                        label: 'Privacy Policy',
                        onTap: () {},
                      ),
                      _SettingTile(
                        icon: Icons.help_outline_rounded,
                        label: 'Help & Support',
                        onTap: () {},
                      ),

                      const SizedBox(height: 24),

                      AppButton(
                        label: 'Sign Out',
                        variant: AppButtonVariant.danger,
                        icon: Icons.logout_rounded,
                        onPressed: () async {
                          await ref
                              .read(authNotifierProvider.notifier)
                              .signOut();
                          if (context.mounted) {
                            context.go('/login');
                          }
                        },
                      ),

                      const SizedBox(height: 60),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking});
  final Booking booking;

  Color get _statusColor => switch (booking.status) {
        BookingStatus.confirmed => AppTheme.successColor,
        BookingStatus.pending => AppTheme.accentLight,
        BookingStatus.cancelled => AppTheme.errorColor,
        BookingStatus.completed => AppTheme.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final currencyFormat =
        NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                child: Image.network(
                  booking.coverImageUrl,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 64,
                    height: 64,
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    child: const Icon(Icons.landscape_rounded,
                        color: AppTheme.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.destinationName,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${dateFormat.format(booking.checkIn)} → ${dateFormat.format(booking.checkOut)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currencyFormat.format(booking.grandTotal),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Text(
                  booking.status.name.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (booking.status == BookingStatus.completed && !booking.hasReviewed) ...[
            const SizedBox(height: 12),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => WriteReviewSheet.show(context, booking),
                  icon: const Icon(Icons.rate_review_rounded, size: 16),
                  label: const Text('Write a Review'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),

    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
        child: Icon(icon, color: AppTheme.primaryColor, size: 20),
      ),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          size: 14, color: AppTheme.textSecondary),
      onTap: onTap,
    );
  }
}

Future<void> _showEditProfileDialog(BuildContext context, WidgetRef ref, String currentName) async {
  final controller = TextEditingController(text: currentName);
  
  return showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Edit Profile'),
        content: AppTextField(
          controller: controller,
          hintText: 'Display Name',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              try {
                await ref.read(authRepositoryProvider).updateDisplayName(controller.text.trim());
                if (context.mounted) Navigator.pop(context);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to update: $e')),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      );
    },
  );
}

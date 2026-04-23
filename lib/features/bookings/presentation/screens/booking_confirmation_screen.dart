import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/config/theme.dart';
import '../../data/repositories/booking_repository_impl.dart';
import '../../../../shared/widgets/app_button.dart';

/// Success screen shown after a booking is confirmed.
class BookingConfirmationScreen extends ConsumerWidget {
  const BookingConfirmationScreen({super.key, required this.bookingId});
  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingByIdProvider(bookingId));
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ── Lottie success animation ─────────────────────────────────
                SizedBox(
                  height: 200,
                  child: LottieBuilder.network(
                    'https://assets2.lottiefiles.com/packages/lf20_jbrw3hcz.json',
                    repeat: false,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.successColor,
                      size: 100,
                    ),
                  ),
                ).animate().scale(duration: 600.ms),

                const SizedBox(height: 32),

                Text(
                  '🎉 Booking Confirmed!',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms),

                const SizedBox(height: 16),

                bookingAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (_, __) => const SizedBox(),
                  data: (booking) => Column(
                    children: [
                      Text(
                        'Your trip to ${booking.destinationName} for ${booking.adults + booking.children} travelers is confirmed. We\'ve sent a receipt to ${booking.leadTravelerEmail}.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 600.ms),
                      const SizedBox(height: 12),
                    ]
                  ),
                ),

                // ── Booking ID ────────────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.confirmation_number_rounded,
                          color: AppTheme.primaryColor, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Booking #${bookingId.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 800.ms),

                const SizedBox(height: 48),

                AppButton(
                  label: 'View My Bookings',
                  onPressed: () => context.go('/profile'),
                  icon: Icons.person_rounded,
                ).animate().fadeIn(delay: 1000.ms),

                const SizedBox(height: 16),

                AppButton(
                  label: 'Explore More',
                  onPressed: () => context.go('/home'),
                  variant: AppButtonVariant.secondary,
                  icon: Icons.explore_rounded,
                ).animate().fadeIn(delay: 1100.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

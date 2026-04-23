import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../core/config/theme.dart';
import '../../../../core/services/payment_service.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../../../features/packages/data/models/package_model.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/error_view.dart';

// ── State class for the booking form ─────────────────────────────────────────
class BookingFormState {
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int adults;
  final int children;
  final String specialRequests;
  final bool isLoading;
  final String? error;

  const BookingFormState({
    this.checkIn,
    this.checkOut,
    this.adults = 1,
    this.children = 0,
    this.specialRequests = '',
    this.isLoading = false,
    this.error,
  });

  BookingFormState copyWith({
    DateTime? checkIn,
    DateTime? checkOut,
    int? adults,
    int? children,
    String? specialRequests,
    bool? isLoading,
    String? error,
  }) =>
      BookingFormState(
        checkIn: checkIn ?? this.checkIn,
        checkOut: checkOut ?? this.checkOut,
        adults: adults ?? this.adults,
        children: children ?? this.children,
        specialRequests: specialRequests ?? this.specialRequests,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  int get totalTravelers => adults + children;
}

class BookingNotifier extends StateNotifier<BookingFormState> {
  BookingNotifier() : super(const BookingFormState());

  void setCheckIn(DateTime date) {
    state = state.copyWith(checkIn: date, checkOut: null);
  }

  void setCheckOut(DateTime date) {
    state = state.copyWith(checkOut: date);
  }

  void incrementAdults() {
    if (state.adults < 10) state = state.copyWith(adults: state.adults + 1);
  }

  void decrementAdults() {
    if (state.adults > 1) state = state.copyWith(adults: state.adults - 1);
  }

  void incrementChildren() {
    if (state.children < 6) {
      state = state.copyWith(children: state.children + 1);
    }
  }

  void decrementChildren() {
    if (state.children > 0) {
      state = state.copyWith(children: state.children - 1);
    }
  }

  void setSpecialRequests(String v) =>
      state = state.copyWith(specialRequests: v);

  bool get isValid => state.checkIn != null && state.checkOut != null;
}

final bookingNotifierProvider =
    StateNotifierProvider.autoDispose<BookingNotifier, BookingFormState>((ref) {
  return BookingNotifier();
});

/// Booking form screen — date selection, traveler counts, lead traveler details.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key, required this.packageId});
  final String packageId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _requestsController = TextEditingController();

  bool _isProcessingPayment = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _requestsController.dispose();
    super.dispose();
  }

  Future<void> _handleBooking() async {
    if (!_formKey.currentState!.validate()) return;
    final form = ref.read(bookingNotifierProvider);
    if (!ref.read(bookingNotifierProvider.notifier).isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select travel dates.')),
      );
      return;
    }

    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    final packageAsync = ref.read(packageByIdProvider(widget.packageId));
    final package = packageAsync.valueOrNull;
    if (package == null) return;

    final grandTotal =
        package.finalPricePerPerson * form.totalTravelers * 1.06; // 6% tax

    setState(() => _isProcessingPayment = true);
    
    try {
      final paymentResult = await PaymentService.processPayment(
        amount: grandTotal,
        currency: 'INR',
      );
      
      if (!paymentResult.success) {
        if (mounted) {
          setState(() => _isProcessingPayment = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(paymentResult.errorMessage ?? 'Payment failed')),
          );
        }
        return;
      }

      final bookingId = await ref
          .read(bookingRepositoryProvider)
          .createBooking(
            userId: user.id,
            packageId: package.id,
            destinationId: package.destinationId,
            packageTitle: package.title,
            destinationName: package.destinationName,
            coverImageUrl: package.coverImageUrl,
            checkIn: form.checkIn!,
            checkOut: form.checkOut!,
            adults: form.adults,
            children: form.children,
            leadName: _nameController.text.trim(),
            leadEmail: _emailController.text.trim(),
            pricePerPerson: package.finalPricePerPerson,
            grandTotal: grandTotal,
            specialRequests: _requestsController.text.trim(),
            paymentStatus: 'paid',
            transactionId: paymentResult.transactionId,
          );

      if (mounted) {
        context.pushReplacement('/booking/confirmation/$bookingId');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(bookingNotifierProvider);
    final notifier = ref.read(bookingNotifierProvider.notifier);
    final packageAsync = ref.watch(packageByIdProvider(widget.packageId));
    final currencyFormat =
        NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Your Trip'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: packageAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorView(message: e.toString(), onRetry: () {}),
        data: (package) {
          final grandTotal = package.finalPricePerPerson *
              formState.totalTravelers *
              1.06;

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // ── Package Summary Card ────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.05),
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusSmall),
                        child: Image.network(
                          package.coverImageUrl,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 60,
                            height: 60,
                            color: AppTheme.primaryColor.withOpacity(0.2),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(package.title,
                                style:
                                    Theme.of(context).textTheme.titleMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(
                              '${package.durationDays}D/${package.durationNights}N • ${currencyFormat.format(package.finalPricePerPerson)}/person',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),

                const SizedBox(height: 28),

                // ── Date Calendar ───────────────────────────────────────────
                Text('Select Dates',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                TableCalendar(
                  firstDay: DateTime.now(),
                  lastDay: DateTime.now().add(const Duration(days: 365)),
                  focusedDay: formState.checkIn ?? DateTime.now(),
                  rangeStartDay: formState.checkIn,
                  rangeEndDay: formState.checkOut,
                  rangeSelectionMode: RangeSelectionMode.enforced,
                  calendarStyle: CalendarStyle(
                    rangeHighlightColor:
                        AppTheme.primaryColor.withOpacity(0.2),
                    rangeStartDecoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    rangeEndDecoration: const BoxDecoration(
                      color: AppTheme.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                  onRangeSelected: (start, end, _) {
                    if (start != null) notifier.setCheckIn(start);
                    if (end != null) notifier.setCheckOut(end);
                  },
                ),

                const SizedBox(height: 28),

                // ── Traveler Count ──────────────────────────────────────────
                Text('Travellers',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                _TravelerCounter(
                  label: 'Adults',
                  sublabel: '13+ years',
                  count: formState.adults,
                  onIncrement: notifier.incrementAdults,
                  onDecrement: notifier.decrementAdults,
                ),
                const SizedBox(height: 12),
                _TravelerCounter(
                  label: 'Children',
                  sublabel: '2–12 years',
                  count: formState.children,
                  onIncrement: notifier.incrementChildren,
                  onDecrement: notifier.decrementChildren,
                ),

                const SizedBox(height: 28),

                // ── Lead Traveler ───────────────────────────────────────────
                Text('Lead Traveller Details',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _nameController,
                  hintText: 'Full Name',
                  labelText: 'Full Name',
                  prefixIcon: Icons.person_rounded,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _emailController,
                  hintText: 'Email Address',
                  labelText: 'Email',
                  prefixIcon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? 'Enter valid email' : null,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _requestsController,
                  hintText: 'Vegetarian meals, window seat...',
                  labelText: 'Special Requests (optional)',
                  prefixIcon: Icons.notes_rounded,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                ),

                const SizedBox(height: 32),

                // ── Price Summary ───────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius:
                        BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                  child: Column(
                    children: [
                      _PriceRow(
                        label:
                            '${currencyFormat.format(package.finalPricePerPerson)} × ${formState.totalTravelers} travellers',
                        value: currencyFormat.format(
                            package.finalPricePerPerson *
                                formState.totalTravelers),
                      ),
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: 'Taxes & Fees (6%)',
                        value: currencyFormat.format(
                            package.finalPricePerPerson *
                                formState.totalTravelers *
                                0.06),
                      ),
                      const Divider(color: Colors.white30, height: 24),
                      _PriceRow(
                        label: 'Total',
                        value: currencyFormat.format(grandTotal),
                        isBold: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                AppButton(
                  label: _isProcessingPayment ? 'Processing Payment...' : 'Confirm Booking & Pay',
                  onPressed: _handleBooking,
                  isLoading: _isProcessingPayment,
                  icon: Icons.check_circle_rounded,
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TravelerCounter extends StatelessWidget {
  const _TravelerCounter({
    required this.label,
    required this.sublabel,
    required this.count,
    required this.onIncrement,
    required this.onDecrement,
  });

  final String label;
  final String sublabel;
  final int count;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            Text(sublabel,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            _CounterButton(icon: Icons.remove, onTap: onDecrement),
            SizedBox(
              width: 40,
              child: Center(
                child: Text(
                  '$count',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            _CounterButton(icon: Icons.add, onTap: onIncrement),
          ],
        ),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.dividerColor),
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
        child: Icon(icon, size: 18, color: AppTheme.primaryColor),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(
      {required this.label, required this.value, this.isBold = false});
  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            fontSize: isBold ? 18 : 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
            fontSize: isBold ? 20 : 14,
          ),
        ),
      ],
    );
  }
}

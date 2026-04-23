import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/theme.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../features/bookings/domain/entities/booking.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/repositories/review_repository_impl.dart';

class WriteReviewSheet extends ConsumerStatefulWidget {
  const WriteReviewSheet({super.key, required this.booking});
  final Booking booking;

  /// Helper to show this sheet.
  static Future<void> show(BuildContext context, Booking booking) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => WriteReviewSheet(booking: booking),
    );
  }

  @override
  ConsumerState<WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends ConsumerState<WriteReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  
  double _rating = 5.0;
  String _tripType = 'solo';
  bool _isLoading = false;

  final _tripTypes = [
    {'id': 'solo', 'label': 'Solo'},
    {'id': 'couple', 'label': 'Couple'},
    {'id': 'family', 'label': 'Family'},
    {'id': 'friends', 'label': 'Friends'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(reviewRepositoryProvider).submitReview(
            destinationId: widget.booking.destinationId,
            userId: user.id,
            bookingId: widget.booking.id,
            authorName: user.displayName ?? 'Traveller',
            authorPhotoUrl: user.photoUrl,
            rating: _rating,
            title: _titleController.text.trim(),
            body: _bodyController.text.trim(),
            tripType: _tripType,
          );
      
      // Update booking to mark it as reviewed. We don't have an updateBooking 
      // method out of the box, but in a real app we'd update the booking doc.
      // For now, we will just dismiss the sheet.
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review submitted successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit review: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLarge)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Write a Review', style: Theme.of(context).textTheme.headlineMedium),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'How was your trip to ${widget.booking.destinationName}?',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 24),
              
              // Rating
              Center(
                child: RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => const Icon(
                    Icons.star_rounded,
                    color: AppTheme.starColor,
                  ),
                  onRatingUpdate: (rating) => setState(() => _rating = rating),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Trip Type
              Text('Trip Type', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _tripTypes.map((type) {
                  final isSelected = _tripType == type['id'];
                  return ChoiceChip(
                    label: Text(type['label'] as String),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _tripType = type['id'] as String);
                    },
                    selectedColor: AppTheme.primaryColor.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              AppTextField(
                controller: _titleController,
                labelText: 'Review Title',
                hintText: 'Sum up your experience',
                validator: (v) => v!.isEmpty ? 'Title is required' : null,
              ),
              
              const SizedBox(height: 16),
              
              AppTextField(
                controller: _bodyController,
                labelText: 'Review Body',
                hintText: 'Share the details of your adventure...',
                maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Please write your review' : null,
              ),
              
              const SizedBox(height: 32),
              
              AppButton(
                label: 'Submit Review',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

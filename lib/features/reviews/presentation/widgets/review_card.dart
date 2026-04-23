import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/theme.dart';
import '../../data/repositories/review_repository_impl.dart';

/// Card widget for displaying a single review.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Author row ───────────────────────────────────────────────────
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                backgroundImage: review.authorPhotoUrl != null
                    ? CachedNetworkImageProvider(review.authorPhotoUrl!)
                    : null,
                child: review.authorPhotoUrl == null
                    ? Text(
                        review.authorName.isNotEmpty
                            ? review.authorName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          review.authorName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (review.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded,
                              color: AppTheme.primaryColor, size: 14),
                        ],
                      ],
                    ),
                    Text(
                      DateFormat('MMM yyyy').format(review.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              RatingBarIndicator(
                rating: review.overallRating,
                itemBuilder: (_, __) => const Icon(Icons.star_rounded,
                    color: AppTheme.starColor),
                itemCount: 5,
                itemSize: 16,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Title ────────────────────────────────────────────────────────
          Text(review.title,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),

          // ── Body ─────────────────────────────────────────────────────────
          Text(
            review.body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.6,
                ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 12),

          // ── Helpful votes & trip type ─────────────────────────────────────
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.luggage_rounded,
                        color: AppTheme.textSecondary, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      review.travelType,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const Icon(Icons.thumb_up_outlined,
                  size: 14, color: AppTheme.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${review.helpfulVotes} helpful',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/config/theme.dart';

/// Full-screen loading overlay with shimmer animation.
/// Wrap around content while async data is loading.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner placeholder
            _ShimmerBox(height: 200, borderRadius: AppTheme.radiusLarge),
            SizedBox(height: 24),
            // Title
            _ShimmerBox(height: 20, width: 160),
            SizedBox(height: 12),
            _ShimmerBox(height: 14, width: 240),
            SizedBox(height: 24),
            // Cards row
            Row(
              children: [
                Expanded(
                    child: _ShimmerBox(
                        height: 200, borderRadius: AppTheme.radiusMedium)),
                SizedBox(width: 16),
                Expanded(
                    child: _ShimmerBox(
                        height: 200, borderRadius: AppTheme.radiusMedium)),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _ShimmerBox(
                        height: 200, borderRadius: AppTheme.radiusMedium)),
                SizedBox(width: 16),
                Expanded(
                    child: _ShimmerBox(
                        height: 200, borderRadius: AppTheme.radiusMedium)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple card-row shimmer for list screens.
class ListLoadingOverlay extends StatelessWidget {
  const ListLoadingOverlay({super.key, this.itemCount = 6});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade200,
      highlightColor: Colors.grey.shade100,
      child: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: itemCount,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (_, __) => const Row(
          children: [
            _ShimmerBox(
                height: 80, width: 80, borderRadius: AppTheme.radiusMedium),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerBox(height: 16),
                  SizedBox(height: 8),
                  _ShimmerBox(height: 12, width: 120),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    this.height = 100,
    this.width,
    this.borderRadius = 8,
  });

  final double height;
  final double? width;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

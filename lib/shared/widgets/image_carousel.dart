import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/config/theme.dart';

/// Swipeable image carousel with smooth page indicator dots.
/// Used on [DestinationDetailScreen] and [PackageDetailScreen].
class ImageCarousel extends StatefulWidget {
  const ImageCarousel({
    super.key,
    required this.imageUrls,
    this.height = 320,
  });

  final List<String> imageUrls;
  final double height;

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Carousel ────────────────────────────────────────────────────────
        CarouselSlider.builder(
          itemCount: widget.imageUrls.length,
          itemBuilder: (context, index, _) {
            return CachedNetworkImage(
              imageUrl: widget.imageUrls[index],
              width: double.infinity,
              height: widget.height,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: AppTheme.primaryColor.withOpacity(0.1),
              ),
              errorWidget: (_, __, ___) => Container(
                color: AppTheme.primaryColor.withOpacity(0.1),
                child: const Icon(Icons.image_not_supported),
              ),
            );
          },
          options: CarouselOptions(
            height: widget.height,
            viewportFraction: 1.0,
            enableInfiniteScroll: widget.imageUrls.length > 1,
            autoPlay: widget.imageUrls.length > 1,
            autoPlayInterval: const Duration(seconds: 5),
            onPageChanged: (index, _) =>
                setState(() => _currentIndex = index),
          ),
        ),

        // ── Page indicator ──────────────────────────────────────────────────
        if (widget.imageUrls.length > 1)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: AnimatedSmoothIndicator(
                activeIndex: _currentIndex,
                count: widget.imageUrls.length,
                effect: const ExpandingDotsEffect(
                  dotHeight: 6,
                  dotWidth: 6,
                  activeDotColor: Colors.white,
                  dotColor: Colors.white54,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

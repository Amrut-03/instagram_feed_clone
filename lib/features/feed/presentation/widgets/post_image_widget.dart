import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:insatgram_feed_clone/features/feed/domain/entities/post.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';

/// Displays a single post image or a swipeable carousel.
/// Supports pinch-to-zoom on each image via [PhotoViewGallery].
class PostImageWidget extends StatefulWidget {
  final Post post;

  const PostImageWidget({super.key, required this.post});

  @override
  State<PostImageWidget> createState() => _PostImageWidgetState();
}

class _PostImageWidgetState extends State<PostImageWidget> {
  // ── Carousel state ───────────────────────────────────────────────────────
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  final PageController _pageController = PageController();

  // Double-tap like animation overlay
  final ValueNotifier<bool> _showHeartOverlay = ValueNotifier<bool>(false);
  bool _isAnimatingLikeLottie = false;

  @override
  void dispose() {
    _pageController.dispose();
    _currentIndex.dispose();
    _showHeartOverlay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrls = widget.post.imageUrls;
    final isCarousel = imageUrls.length > 1;

    return ValueListenableBuilder<int>(
      valueListenable: _currentIndex,
      builder: (context, currentIndex, _) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── Image / Carousel ───────────────────────────────────────────
            Stack(
              children: [
                SizedBox(
                  height: 400,
                  child: PhotoViewGallery(
                    pageController: _pageController,
                    pageOptions: imageUrls
                        .map(
                          (url) => PhotoViewGalleryPageOptions(
                            imageProvider: NetworkImage(url),
                            initialScale: PhotoViewComputedScale.contained,
                            minScale: PhotoViewComputedScale.contained,
                            maxScale: PhotoViewComputedScale.covered * 3.5,
                            heroAttributes: PhotoViewHeroAttributes(tag: url),
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: Colors.white38,
                                size: 40,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onPageChanged: (index) {
                      _currentIndex.value = index;
                    },
                    scrollPhysics: const BouncingScrollPhysics(),
                  ),
                ),
                // Transparent layer to catch double-tap without blocking zoom
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onDoubleTap: () {
                      context
                          .read<FeedBloc>()
                          .add(ToggleLike(widget.post.id));
                      _showHeartOverlay.value = true;
                    },
                  ),
                ),
                // ── Page counter badge ──────────────────────────────────────
                if (isCarousel)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${currentIndex + 1}/${imageUrls.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                // ── Double-tap like animation (Lottie) ─────────────────────
                ValueListenableBuilder<bool>(
                  valueListenable: _showHeartOverlay,
                  builder: (context, showHeart, __) {
                    if (!showHeart) return const SizedBox.shrink();
                    return Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: Lottie.asset(
                            'assets/lottie/like_animation.json',
                            repeat: false,
                            onLoaded: (composition) {
                              if (_isAnimatingLikeLottie) return;
                              _isAnimatingLikeLottie = true;
                              Future.delayed(composition.duration, () {
                                if (mounted) {
                                  _showHeartOverlay.value = false;
                                  _isAnimatingLikeLottie = false;
                                }
                              });
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            // ── Dot indicators ──────────────────────────────────────────
            if (isCarousel)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(imageUrls.length, (i) {
                    final active = i == currentIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 6 : 5,
                      height: active ? 6 : 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active
                            ? const Color.fromARGB(255, 144, 44, 171)
                            : Colors.white.withOpacity(0.5),
                      ),
                    );
                  }),
                ),
              ),
          ],
        );
      },
    );
  }
}

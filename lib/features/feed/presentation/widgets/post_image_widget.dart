import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:insatgram_feed_clone/features/feed/domain/entities/post.dart';
import 'package:shimmer/shimmer.dart';
import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';

/// Displays a single post image or a swipeable carousel.
/// Supports pinch-to-zoom on each image via [InteractiveViewer].
/// When the pinch gesture ends the image animates back to its original scale
/// and position (snap-back to [Matrix4.identity]).
class PostImageWidget extends StatefulWidget {
  final Post post;

  const PostImageWidget({super.key, required this.post});

  @override
  State<PostImageWidget> createState() => _PostImageWidgetState();
}

class _PostImageWidgetState extends State<PostImageWidget>
    with TickerProviderStateMixin {
  // ── Carousel state ───────────────────────────────────────────────────────
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  final PageController _pageController = PageController();

  // ── Zoom state (one controller per page, keyed by index) ─────────────────
  final Map<int, TransformationController> _transformControllers = {};
  AnimationController? _snapBackController;
  Animation<Matrix4>? _snapBackAnimation;
  final ValueNotifier<bool> _showHeartOverlay = ValueNotifier<bool>(false);
  bool _isAnimatingLikeLottie = false;

  TransformationController _controllerFor(int index) {
    return _transformControllers.putIfAbsent(
      index,
      () => TransformationController(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _snapBackController?.dispose();
    for (final c in _transformControllers.values) {
      c.dispose();
    }
    _currentIndex.dispose();
    _showHeartOverlay.dispose();
    super.dispose();
  }

  // ── Animated snap-back to identity ───────────────────────────────────────

  void _snapBack(int pageIndex) {
    final controller = _controllerFor(pageIndex);
    final currentMatrix = controller.value;

    // If already at identity there's nothing to animate.
    if (currentMatrix == Matrix4.identity()) return;

    _snapBackController?.dispose();
    _snapBackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _snapBackAnimation = Matrix4Tween(
      begin: currentMatrix,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(
      parent: _snapBackController!,
      curve: Curves.easeOutCubic,
    ));

    _snapBackAnimation!.addListener(() {
      controller.value = _snapBackAnimation!.value;
    });

    _snapBackController!.forward();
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
                  child: isCarousel
                      ? PageView.builder(
                          controller: _pageController,
                          itemCount: imageUrls.length,
                          // Disable page swiping while the user is zoomed in
                          physics: _controllerFor(currentIndex).value ==
                                  Matrix4.identity()
                              ? const PageScrollPhysics()
                              : const NeverScrollableScrollPhysics(),
                          onPageChanged: (index) {
                            _currentIndex.value = index;
                          },
                          itemBuilder: (_, i) =>
                              _buildZoomableImage(imageUrls[i], i),
                        )
                      : _buildZoomableImage(imageUrls.first, 0),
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

  // ── Zoomable image wrapper ─────────────────────────────────────────────────

  Widget _buildZoomableImage(String url, int pageIndex) {
    final transformController = _controllerFor(pageIndex);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () {
        // Like the post via BLoC
        context.read<FeedBloc>().add(ToggleLike(widget.post.id));
        // Show big heart briefly
        _showHeartOverlay.value = true;
      },
      child: InteractiveViewer(
        transformationController: transformController,
        // Clip.none lets the zoomed content render above adjacent widgets
        clipBehavior: Clip.none,
        panEnabled: true,
        scaleEnabled: true,
        minScale: 1.0,
        maxScale: 4.0,
        child: _buildImage(url),
      ),
    );
  }

  // ── Single cached image with tap-to-retry on error ────────────────────────

  Widget _buildImage(String url) {
    return _RetryableImage(url: url);
  }
}

/// A self-contained cached image that shows a tap-to-retry error state.
/// Tapping the error UI increments [_retryKey], which changes the widget
/// key and forces [CachedNetworkImage] to perform a fresh network request.
class _RetryableImage extends StatefulWidget {
  final String url;
  const _RetryableImage({required this.url});

  @override
  State<_RetryableImage> createState() => _RetryableImageState();
}

class _RetryableImageState extends State<_RetryableImage> {
  int _retryKey = 0;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      // Changing the key forces a fresh fetch on retry
      key: ValueKey('${widget.url}_$_retryKey'),
      imageUrl: widget.url,
      width: double.infinity,
      height: 400,
      fit: BoxFit.cover,
      // ── Shimmer placeholder while loading ─────────────────────────────
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: const Color(0xFF1A1A1A),
        highlightColor: const Color(0xFF3A3A3A),
        child: Container(color: Colors.white),
      ),
      // ── Tap-to-retry error state ───────────────────────────────────────
      errorWidget: (context, url, error) => GestureDetector(
        onTap: () => setState(() => _retryKey++),
        child: Container(
          color: const Color(0xFF1A1A1A),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  color: Colors.white38,
                  size: 40,
                ),
                SizedBox(height: 10),
                Text(
                  'Tap to retry',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

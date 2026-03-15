import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:insatgram_feed_clone/features/feed/domain/entities/post.dart';

import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../../../../core/ui/app_assets.dart';

/// Action bar: like, comment, share, save.
/// Like and Save dispatch BLoC events so the state is the single source of truth.
class PostActionsWidget extends StatefulWidget {
  final Post post;

  const PostActionsWidget({super.key, required this.post});

  @override
  State<PostActionsWidget> createState() => _PostActionsWidgetState();
}

class _PostActionsWidgetState extends State<PostActionsWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartController;
  late Animation<double> _heartScale;

  Widget _assetIcon({
    required String assetPath,
    required Widget fallback,
    double size = 24,
    Color color = Colors.white,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        color: color,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Center(child: fallback),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _heartScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(_heartController);
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _onLikeTap() {
    context.read<FeedBloc>().add(ToggleLike(widget.post.id));
    _heartController.forward(from: 0);
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white70, size: 18),
              SizedBox(width: 10),
              Text(
                'Feature coming soon',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF262626),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _onSaveTap() {
    context.read<FeedBloc>().add(ToggleSave(widget.post.id));
  }

  String _formatCount(int count) {
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: Row(
        children: [
          // ── Like ──────────────────────────────────────────────
          ScaleTransition(
            scale: _heartScale,
            child: GestureDetector(
              onTap: _onLikeTap,
              child: _assetIcon(
                assetPath:
                    post.isLiked ? AppAssets.likeFilledPng : AppAssets.likePng,
                size: 26, // match Material icon visual box
                // Let the PNG define its own colours (outline vs solid red)
                color: Colors.white,
                fallback: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked ? const Color(0xFFED4956) : Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            _formatCount(post.likesCount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 16.w),

          // ── Comment ───────────────────────────────────────────
          GestureDetector(
            onTap: _showComingSoon,
            child: _assetIcon(
              assetPath: AppAssets.commentPng,
              size: 22,
              fallback: const Icon(
                Icons.chat_bubble_outline,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            _formatCount(post.commentCount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 16.w),

          // ── Share ─────────────────────────────────────────────
          GestureDetector(
            onTap: _showComingSoon,
            child: _assetIcon(
              assetPath: AppAssets.sendPng,
              size: 22,
              fallback: const Icon(
                Icons.send_outlined,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const Spacer(),

          // ── Save ──────────────────────────────────────────────
          GestureDetector(
            onTap: _onSaveTap,
            child: _assetIcon(
              assetPath: post.isSaved
                  ? AppAssets.saveFilledPng
                  : AppAssets.savePng,
              size: 26, // keep filled and outline in the same box
              color: Colors.white,
              fallback: Icon(
                post.isSaved ? Icons.bookmark : Icons.bookmark_border,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shimmer loading placeholder that mimics the full feed
/// (stories tray + 3 post skeletons) shown while [FeedLoading].
class FeedShimmer extends StatelessWidget {
  const FeedShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4, // 1 stories + 3 posts
      itemBuilder: (_, index) {
        if (index == 0) return const _StoriesShimmer();
        return const _PostShimmer();
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared shimmer colours
// ─────────────────────────────────────────────────────────────────────────────

const _baseColor = Color(0xFF1E1E1E);
const _highlightColor = Color(0xFF3A3A3A);

// ─────────────────────────────────────────────────────────────────────────────
// Stories tray shimmer
// ─────────────────────────────────────────────────────────────────────────────

class _StoriesShimmer extends StatelessWidget {
  const _StoriesShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _baseColor,
      highlightColor: _highlightColor,
      child: Container(
        height: 120,
        color: Colors.black,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: 7,
          itemBuilder: (_, index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Match StoryBarWidget: outer ring + inner circle
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer ring
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.white, // shimmer will animate over this
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        width: 85,
                        height: 85,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 3),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Username bar
                Container(
                  width: 54,
                  height: 9,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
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

// ─────────────────────────────────────────────────────────────────────────────
// Single post card shimmer
// ─────────────────────────────────────────────────────────────────────────────

class _PostShimmer extends StatelessWidget {
  const _PostShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _baseColor,
      highlightColor: _highlightColor,
      child: Container(
        color: Colors.black,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row: avatar + name lines ──────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  // Profile picture circle
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Username
                      _shimmerBox(width: 120, height: 11),
                      const SizedBox(height: 5),
                      // Location / subtitle
                      _shimmerBox(width: 80, height: 9),
                    ],
                  ),
                  const Spacer(),
                  // ⋮ more-options dots
                  _shimmerBox(width: 20, height: 4),
                ],
              ),
            ),

            // ── Post image area (matches PostImageWidget height) ──────────
            Container(
              height: 400,
              color: Colors.white,
            ),

            // ── Action icons row ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: Row(
                children: [
                  _shimmerBox(width: 26, height: 26, radius: 4),
                  const SizedBox(width: 16),
                  _shimmerBox(width: 26, height: 26, radius: 4),
                  const SizedBox(width: 16),
                  _shimmerBox(width: 26, height: 26, radius: 4),
                  const Spacer(),
                  _shimmerBox(width: 26, height: 26, radius: 4),
                ],
              ),
            ),

            // ── Likes count ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: _shimmerBox(width: 90, height: 10),
            ),

            // ── Caption: username + text ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
              child: Row(
                children: [
                  _shimmerBox(width: 80, height: 10),
                  const SizedBox(width: 6),
                  _shimmerBox(width: 160, height: 10),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: _shimmerBox(width: 140, height: 9),
            ),

            // ── Divider ──────────────────────────────────────────────────
            Divider(
              color: Colors.white.withOpacity(0.06),
              height: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    double radius = 6,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

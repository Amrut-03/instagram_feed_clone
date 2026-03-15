import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
        height: 120.h,
        color: Colors.black,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          itemCount: 7,
          itemBuilder: (_, index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 6.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Match StoryBarWidget: outer ring + inner circle
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer ring
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: const BoxDecoration(
                        color: Colors.white, // shimmer will animate over this
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        width: 85.w,
                        height: 85.w,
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
                // Username bar
                Container(
                  width: 54.w,
                  height: 9.h,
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
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 8.h),
              child: Row(
                children: [
                  // Profile picture circle
                  Container(
                    width: 38.w,
                    height: 38.w,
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
              height: 400.h,
              color: Colors.white,
            ),

            // ── Action icons row ─────────────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 6.h),
              child: Row(
                children: [
                  _shimmerBox(width: 26, height: 26, radius: 4),
                  SizedBox(width: 16.w),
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
              padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 4.h),
              child: _shimmerBox(width: 90.w, height: 10.h),
            ),

            // ── Caption: username + text ─────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 2.h, 12.w, 4.h),
              child: Row(
                children: [
                  _shimmerBox(width: 80.w, height: 10.h),
                  SizedBox(width: 6.w),
                  _shimmerBox(width: 160.w, height: 10.h),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
              child: _shimmerBox(width: 140.w, height: 9.h),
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

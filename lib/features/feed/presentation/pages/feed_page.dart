import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../bloc/feed_bloc.dart';
import '../bloc/feed_event.dart';
import '../bloc/feed_state.dart';
import '../widgets/post_card_widget.dart';
import '../widgets/feed_shimmer_widget.dart';
import '../widgets/story_bar_widget.dart';
import '../../../../core/ui/app_assets.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final ScrollController _scrollController = ScrollController();
  // Local flag: prevents the scroll listener firing LoadMorePosts multiple
  // times in quick succession before the BLoC state has propagated back.
  bool _isPaginating = false;

  @override
  void initState() {
    super.initState();
    context.read<FeedBloc>().add(const LoadPosts());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final state = context.read<FeedBloc>().state;

    // Reset the local guard as soon as the BLoC confirms it has finished loading.
    if (state is FeedLoaded && !state.isLoadingMore) {
      _isPaginating = false;
    }

    if (_isBottom && !_isPaginating) {
      _isPaginating = true;
      context.read<FeedBloc>().add(const LoadMorePosts());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= maxScroll - 300;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(),
      bottomNavigationBar: const _BottomNavBar(),
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          if (state is FeedInitial || state is FeedLoading) {
            return _buildShimmerLoader();
          }

          if (state is FeedLoaded) {
            // Total items = 1 (stories) + posts.length + 1 (pagination footer)
            final itemCount = 1 + state.posts.length + 1;

            return RefreshIndicator(
              color: Colors.white,
              backgroundColor: Colors.black,
              onRefresh: () async {
                context.read<FeedBloc>().add(const LoadPosts());
                // Give BLoC time to emit FeedLoading before we release
                await Future.delayed(const Duration(milliseconds: 800));
              },
              child: ListView.builder(
                controller: _scrollController,
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  // ── index 0 : Stories tray ─────────────────────────────
                  if (index == 0) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StoryBarWidget(),
                      ],
                    );
                  }

                  // ── index 1 … posts.length : Post cards ───────────────
                  final postIndex = index - 1;
                  if (postIndex < state.posts.length) {
                    return PostCardWidget(post: state.posts[postIndex]);
                  }

                  // ── last item : Pagination footer ──────────────────────
                  if (state.isLoadingMore) {
                    return const _LoadingMoreIndicator();
                  }
                  if (state.hasReachedMax) {
                    return const _EndOfFeedMessage();
                  }
                  return const SizedBox.shrink();
                },
              ),
            );
          }

          if (state is FeedError) {
            return _buildErrorState(state.message);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  // ─────────────────────────── App Bar ───────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: Icon(Icons.add, color: Colors.white, size: 28.sp),
      centerTitle: true,
      backgroundColor: Colors.black,
      elevation: 0,
      title: SvgPicture.asset(
        AppAssets.instagramWordmarkSvg,
        height: 28.h,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
      actions: [
        // Notifications (heart) icon
        IconButton(
          tooltip: 'Notifications',
          icon: Icon(Icons.favorite_border,
              color: Colors.white, size: 24.sp),
          onPressed: () {},
        ),  
      ],
    );
  }

  // ─────────────────────────── Shimmer skeleton ───────────────────────────────

  Widget _buildShimmerLoader() => const FeedShimmer();

  // ─────────────────────────── Error state ────────────────────────────────────

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded,
              color: Colors.white38, size: 60.sp),
          SizedBox(height: 12.h),
          Text(
            message,
            style: const TextStyle(color: Colors.white54),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0095F6),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => context.read<FeedBloc>().add(const LoadPosts()),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────── Helper widgets ────────────────────────────────

class _LoadingMoreIndicator extends StatelessWidget {
  const _LoadingMoreIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white38),
          ),
        ),
      ),
    );
  }
}

class _EndOfFeedMessage extends StatelessWidget {
  const _EndOfFeedMessage();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          "You're all caught up 🎉",
          style: TextStyle(color: Colors.white38, fontSize: 13),
        ),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  Widget _navIcon({
    required String assetPath,
    required IconData fallback,
    bool isActive = false,
    double boxSize = 28,
    double iconSize = 22,
  }) {
    final color = isActive ? Colors.white : Colors.white;
    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: Center(
        child: Image.asset(
          assetPath,
          width: iconSize,
          height: iconSize,
          color: color,
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(
          top: BorderSide(
            color: Color(0xFF222222),
            width: 0.4,
          ),
        ),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 6,left: 20, right: 20),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _navIcon(
              assetPath: AppAssets.navHome,
              fallback: Icons.home_outlined,
              isActive: true,
              boxSize: 30,
              iconSize: 26,
            ),
            _navIcon(
              assetPath: AppAssets.navReels,
              fallback: Icons.video_collection_outlined,
              boxSize: 30,
              iconSize: 26,
            ),
            _navIcon(
              assetPath: AppAssets.navShare,
              fallback: Icons.send_outlined,
            ),
            _navIcon(
              assetPath: AppAssets.navSearch,
              fallback: Icons.search,
            ),
            const _BottomNavProfile(),
          ],
        ),
      ),
    );
  }
}

class _BottomNavProfile extends StatelessWidget {
  const _BottomNavProfile();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
            image: const DecorationImage(
              // Same avatar as first story item
              image: NetworkImage('https://i.pravatar.cc/150?img=1'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}



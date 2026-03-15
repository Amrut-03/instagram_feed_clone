import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:insatgram_feed_clone/core/error/result.dart';
import 'package:insatgram_feed_clone/features/feed/domain/entities/post.dart';
import 'package:insatgram_feed_clone/features/feed/domain/usecases/get_posts.dart';
import 'feed_event.dart';
import 'feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final GetPosts getPosts;

  static const int _pageSize = 10;
  int _currentPage = 1;

  FeedBloc({required this.getPosts}) : super(const FeedInitial()) {
    on<LoadPosts>(_onLoadPosts);
    on<LoadMorePosts>(_onLoadMorePosts);
    on<ToggleLike>(_onToggleLike);
    on<ToggleSave>(_onToggleSave);
  }

  // ───────────────────────── Load initial feed / refresh ─────────────────────

  Future<void> _onLoadPosts(
    LoadPosts event,
    Emitter<FeedState> emit,
  ) async {
    emit(const FeedLoading());
    _currentPage = 1;
    final result = await getPosts(page: _currentPage, pageSize: _pageSize);
    if (result is Success<List<Post>>) {
      final posts = result.data;
      _currentPage++;
      emit(FeedLoaded(
        posts: posts,
        hasReachedMax: posts.length < _pageSize,
      ));
    } else if (result is ErrorResult<List<Post>>) {
      emit(FeedError(result.failure.message));
    }
  }

  // ───────────────────────── Pagination: append next page ────────────────────

  Future<void> _onLoadMorePosts(
    LoadMorePosts event,
    Emitter<FeedState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FeedLoaded ||
        currentState.hasReachedMax ||
        currentState.isLoadingMore) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    final result = await getPosts(page: _currentPage, pageSize: _pageSize);
    if (result is ErrorResult<List<Post>>) {
      // Restore previous loaded state on pagination error (no full-screen error)
      emit(currentState.copyWith(isLoadingMore: false));
      return;
    }

    final newPosts = (result as Success<List<Post>>).data;
    _currentPage++;
    if (newPosts.isEmpty) {
      emit(currentState.copyWith(hasReachedMax: true, isLoadingMore: false));
    } else {
      emit(FeedLoaded(
        posts: [...currentState.posts, ...newPosts],
        hasReachedMax: newPosts.length < _pageSize,
        isLoadingMore: false,
      ));
    }
  }

  // ───────────────────────── Toggle like for a post ──────────────────────────

  void _onToggleLike(
    ToggleLike event,
    Emitter<FeedState> emit,
  ) {
    final currentState = state;
    if (currentState is! FeedLoaded) return;

    final updatedPosts = currentState.posts.map((post) {
      if (post.id != event.postId) return post;
      // Return a copy of the post with flipped like state and updated count
      return _toggledLikePost(post);
    }).toList();

    emit(currentState.copyWith(posts: updatedPosts));
  }

  // ───────────────────────── Toggle save for a post ──────────────────────────

  void _onToggleSave(
    ToggleSave event,
    Emitter<FeedState> emit,
  ) {
    final currentState = state;
    if (currentState is! FeedLoaded) return;

    final updatedPosts = currentState.posts.map((post) {
      if (post.id != event.postId) return post;
      return _toggledSavePost(post);
    }).toList();

    emit(currentState.copyWith(posts: updatedPosts));
  }

  // ───────────────────────── Helpers ─────────────────────────────────────────

  /// Returns a new [Post] with `isLiked` and `likesCount` toggled.
  Post _toggledLikePost(Post post) {
    final nowLiked = !post.isLiked;
    return post.copyWith(
      isLiked: nowLiked,
      likesCount: post.likesCount + (nowLiked ? 1 : -1),
    );
  }

  /// Returns a new [Post] with `isSaved` toggled.
  Post _toggledSavePost(Post post) {
    return post.copyWith(isSaved: !post.isSaved);
  }
}

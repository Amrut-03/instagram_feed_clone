import 'package:equatable/equatable.dart';

abstract class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

/// Initial load or pull-to-refresh.
class LoadPosts extends FeedEvent {
  const LoadPosts();
}

/// Triggered when user scrolls to the bottom to paginate.
class LoadMorePosts extends FeedEvent {
  const LoadMorePosts();
}

/// Toggles the like state for a post identified by [postId].
class ToggleLike extends FeedEvent {
  final String postId;
  const ToggleLike(this.postId);

  @override
  List<Object?> get props => [postId];
}

/// Toggles the saved/bookmarked state for a post identified by [postId].
class ToggleSave extends FeedEvent {
  final String postId;
  const ToggleSave(this.postId);

  @override
  List<Object?> get props => [postId];
}

import 'package:equatable/equatable.dart';

import '../../domain/entities/post.dart';

abstract class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {
  const FeedInitial();
}

class FeedLoading extends FeedState {
  const FeedLoading();
}

class FeedLoaded extends FeedState {
  final List<Post> posts;
  final bool isLoadingMore;
  final bool hasReachedMax;

  const FeedLoaded({
    required this.posts,
    this.isLoadingMore = false,
    this.hasReachedMax = false,
  });

  FeedLoaded copyWith({
    List<Post>? posts,
    bool? isLoadingMore,
    bool? hasReachedMax,
  }) {
    return FeedLoaded(
      posts: posts ?? this.posts,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [posts, isLoadingMore, hasReachedMax];
}

class FeedError extends FeedState {
  final String message;

  const FeedError(this.message);

  @override
  List<Object?> get props => [message];
}

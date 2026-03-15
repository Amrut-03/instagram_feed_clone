import 'package:equatable/equatable.dart';

class Post extends Equatable {
  final String id;
  final String username;
  final String userProfileImage;
  final List<String> imageUrls; // Supports carousel posts
  final String caption;
  final bool isLiked;
  final bool isSaved;
  final int likesCount;
  final int commentCount; // kept for UI display
  final DateTime postedAt; // kept for relative time display
  final String? location; // kept for UI display

  const Post({
    required this.id,
    required this.username,
    required this.userProfileImage,
    required this.imageUrls,
    required this.caption,
    required this.isLiked,
    required this.isSaved,
    required this.likesCount,
    required this.commentCount,
    required this.postedAt,
    this.location,
  });

  /// Returns a copy of this post with the given fields replaced.
  /// Keeps the entity immutable and allows Bloc to emit updated lists.
  Post copyWith({
    String? id,
    String? username,
    String? userProfileImage,
    List<String>? imageUrls,
    String? caption,
    bool? isLiked,
    bool? isSaved,
    int? likesCount,
    int? commentCount,
    DateTime? postedAt,
    String? location,
  }) {
    return Post(
      id: id ?? this.id,
      username: username ?? this.username,
      userProfileImage: userProfileImage ?? this.userProfileImage,
      imageUrls: imageUrls ?? this.imageUrls,
      caption: caption ?? this.caption,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      likesCount: likesCount ?? this.likesCount,
      commentCount: commentCount ?? this.commentCount,
      postedAt: postedAt ?? this.postedAt,
      location: location ?? this.location,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        userProfileImage,
        imageUrls,
        caption,
        isLiked,
        isSaved,
        likesCount,
        commentCount,
        postedAt,
        location,
      ];
}

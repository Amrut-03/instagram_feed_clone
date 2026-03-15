import '../../domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.username,
    required super.userProfileImage,
    required super.imageUrls,
    required super.caption,
    required super.isLiked,
    required super.isSaved,
    required super.likesCount,
    required super.commentCount,
    required super.postedAt,
    super.location,
  });

  /// Creates a [PostModel] from a JSON map.
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String,
      username: json['username'] as String,
      userProfileImage: json['userProfileImage'] as String,
      imageUrls: List<String>.from(json['imageUrls'] as List),
      caption: json['caption'] as String,
      isLiked: json['isLiked'] as bool,
      isSaved: json['isSaved'] as bool,
      likesCount: json['likesCount'] as int,
      commentCount: json['commentCount'] as int,
      postedAt: DateTime.parse(json['postedAt'] as String),
      location: json['location'] as String?,
    );
  }

  /// Converts this [PostModel] back to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'userProfileImage': userProfileImage,
      'imageUrls': imageUrls,
      'caption': caption,
      'isLiked': isLiked,
      'isSaved': isSaved,
      'likesCount': likesCount,
      'commentCount': commentCount,
      'postedAt': postedAt.toIso8601String(),
      'location': location,
    };
  }
}

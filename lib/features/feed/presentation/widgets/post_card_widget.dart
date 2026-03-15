import 'package:flutter/material.dart';
import 'package:insatgram_feed_clone/features/feed/domain/entities/post.dart';
import 'post_actions_widget.dart';
import 'post_header_widget.dart';
import 'post_image_widget.dart';

class PostCardWidget extends StatelessWidget {
  final Post post;

  const PostCardWidget({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: avatar, username, location, time, more options
          PostHeaderWidget(post: post),

          // Post image
          PostImageWidget(post: post),

          // Action buttons: like, comment, share, bookmark
          // const SizedBox(height: 8),
          PostActionsWidget(post: post),

          // Caption
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${post.username} ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                  TextSpan(
                    text: post.caption,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // View all comments
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              'View all ${post.commentCount} comments',
              style: const TextStyle(color: Colors.white38, fontSize: 13),
            ),
          ),

          // Divider
          Divider(color: Colors.white.withOpacity(0.08), height: 1),
        ],
      ),
    );
  }
}

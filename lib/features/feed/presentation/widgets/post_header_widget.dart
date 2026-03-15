import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:insatgram_feed_clone/features/feed/domain/entities/post.dart';

class PostHeaderWidget extends StatelessWidget {
  final Post post;

  const PostHeaderWidget({super.key, required this.post});

  String _formatTime() {
    final diff = DateTime.now().difference(post.postedAt);
    if (diff.inSeconds < 60) return '${diff.inSeconds}s';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Avatar with Instagram-style gradient ring
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 255, 230, 0),
                  Color.fromARGB(255, 252, 200, 69),
                  Color.fromARGB(255, 242, 114, 45),
                  Color.fromARGB(255, 243, 40, 4),
                  Color.fromARGB(255, 228, 12, 232),
                  Color.fromARGB(255, 96, 15, 236),
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: post.userProfileImage,
                  fit: BoxFit.cover,
                  // Lightweight grey circle while the avatar loads
                  placeholder: (context, url) => Container(
                    color: const Color(0xFF2A2A2A),
                  ),
                  // Fallback person icon if the URL fails
                  errorWidget: (context, url, error) => Container(
                    color: const Color(0xFF2A2A2A),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white38,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                if (post.location != null)
                  Text(
                    post.location!,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {},
            child: const Icon(Icons.more_vert, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}

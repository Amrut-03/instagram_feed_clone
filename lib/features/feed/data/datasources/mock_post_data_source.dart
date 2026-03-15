import '../models/post_model.dart';
import 'post_data_source.dart';

/// Provides mock post data, simulating a paginated API.
class MockPostDataSource implements PostDataSource {
  static final List<Map<String, dynamic>> _mockData = List.generate(40, (i) {
    final index = i + 1;

    // Each post gets 1–3 carousel images
    final imageCount = (index % 3) + 1;
    final imageUrls = List.generate(
      imageCount,
      (j) => 'https://picsum.photos/seed/${index}_$j/800/800',
    );

    final usernames = [
      'travel.vibes', 'photo.daily', 'nature_loves', 'city.explorer',
      'art_of_life', 'coastal.views', 'golden.hour', 'street.shots',
      'minimalist.cam', 'adventure.seeker',
    ];
    final captions = [
      'Lost in the beauty of this world 🌍✨',
      'Every day is a new adventure 🚀',
      'Chasing sunsets and good vibes 🌅',
      'Life is better with a camera in hand 📸',
      'Finding magic in ordinary moments ✨',
      'The world is full of wonders 🌿',
      'Creating memories one click at a time 💫',
      'Beauty is everywhere, just open your eyes 👁',
      'Simple moments, beautiful memories 🌸',
      'Exploring the world one frame at a time 🗺',
    ];
    final locations = [
      'Santorini, Greece', 'Tokyo, Japan', 'Paris, France', null,
      'New York, USA', null, 'Bali, Indonesia', 'London, UK', null, 'Sydney, Australia',
    ];

    return {
      'id': 'post_$index',
      'username': usernames[index % usernames.length],
      'userProfileImage': 'https://i.pravatar.cc/150?img=${(index % 70) + 1}',
      'imageUrls': imageUrls,
      'caption': captions[index % captions.length],
      'isLiked': index % 3 == 0,
      'isSaved': index % 5 == 0,
      'likesCount': (index * 137) % 9800 + 100,
      'commentCount': (index * 23) % 450 + 5,
      'postedAt': DateTime.now().subtract(Duration(hours: index * 2)).toIso8601String(),
      'location': locations[index % locations.length],
    };
  });

  Future<List<PostModel>> getPosts({required int page, required int pageSize}) async {
    // Simulate ~1.5s network latency as per requirements
    await Future.delayed(const Duration(milliseconds: 1500));

    final start = (page - 1) * pageSize;
    if (start >= _mockData.length) return [];

    final end = (start + pageSize).clamp(0, _mockData.length);
    return _mockData
        .sublist(start, end)
        .map((json) => PostModel.fromJson(json))
        .toList();
  }
}

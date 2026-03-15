import '../models/post_model.dart';

/// Abstract contract for fetching post data (remote or mock).
/// Implementations can be swapped for testing or when moving to a real API.
abstract class PostDataSource {
  Future<List<PostModel>> getPosts({
    required int page,
    required int pageSize,
  });
}

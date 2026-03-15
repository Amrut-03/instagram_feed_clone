import '../../../../core/error/result.dart';
import '../entities/post.dart';

abstract class PostRepository {
  /// Fetches a paginated list of posts.
  /// [page] is 1-indexed. [pageSize] is the number of posts per page.
  Future<Result<List<Post>>> getPosts({
    required int page,
    required int pageSize,
  });
}

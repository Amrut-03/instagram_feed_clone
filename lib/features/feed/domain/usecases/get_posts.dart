import '../../../../core/error/result.dart';
import '../entities/post.dart';
import '../repositories/post_repository.dart';

class GetPosts {
  final PostRepository repository;

  const GetPosts(this.repository);

  Future<Result<List<Post>>> call({required int page, int pageSize = 10}) {
    return repository.getPosts(page: page, pageSize: pageSize);
  }
}

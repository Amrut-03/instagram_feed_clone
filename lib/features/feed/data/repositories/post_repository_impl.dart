import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/post.dart';
import '../../domain/repositories/post_repository.dart';
import '../datasources/post_data_source.dart';

class PostRepositoryImpl implements PostRepository {
  final PostDataSource dataSource;

  const PostRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<Post>>> getPosts({
    required int page,
    required int pageSize,
  }) async {
    try {
      final models = await dataSource.getPosts(page: page, pageSize: pageSize);
      return Success<List<Post>>(models);
    } catch (e) {
      return ErrorResult<List<Post>>(ServerFailure(e.toString()));
    }
  }
}

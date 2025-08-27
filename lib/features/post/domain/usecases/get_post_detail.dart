import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';

class GetPostDetail {
  final PostRepository repository;

  GetPostDetail(this.repository);

  Future<Either<Failure, Post>> call(String postId) async {
    try {
      final result = await repository.getPostDetail(postId);
      return Right(result);
    } catch (e) {
return Left(ServerFailure(message: e.toString()));    }
  }
}
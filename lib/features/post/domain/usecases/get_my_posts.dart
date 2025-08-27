import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';

class GetMyPosts {
  final PostRepository repository;

  GetMyPosts(this.repository);

  Future<Either<Failure, List<Post>>> call() async {
    try {
      final result = await repository.getMyPosts();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
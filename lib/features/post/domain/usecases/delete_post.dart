import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';

class DeletePost {
  final PostRepository repository;

  DeletePost(this.repository);

  Future<Either<Failure, void>> call(String postId) async {
    try {
      await repository.deletePost(postId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
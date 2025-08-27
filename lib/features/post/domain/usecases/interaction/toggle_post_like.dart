import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';

class TogglePostLike {
  final PostInteractionRepository repository;
  TogglePostLike(this.repository);

  Future<Either<Failure, bool>> call(String postId) async {
    try {
      final isLiked = await repository.togglePostLike(postId);
      return Right(isLiked);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
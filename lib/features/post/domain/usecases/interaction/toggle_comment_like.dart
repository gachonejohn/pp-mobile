import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';

class ToggleCommentLike {
  final PostInteractionRepository repository;
  ToggleCommentLike(this.repository);

  Future<Either<Failure, bool>> call(String commentId) async {
    try {
      final isLiked = await repository.toggleCommentLike(commentId);
      return Right(isLiked);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';

class DeleteComment {
  final PostInteractionRepository repository;
  DeleteComment(this.repository);

  Future<Either<Failure, void>> call(String commentId) async {
    try {
      await repository.deleteComment(commentId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
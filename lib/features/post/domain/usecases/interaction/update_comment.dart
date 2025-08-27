import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';

class UpdateComment {
  final PostInteractionRepository repository;
  UpdateComment(this.repository);

  Future<Either<Failure, PostComment>> call(String commentId, String content) async {
    try {
      final comment = await repository.updateComment(commentId, content);
      return Right(comment);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
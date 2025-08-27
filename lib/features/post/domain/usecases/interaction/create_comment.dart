import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';

class CreateComment {
  final PostInteractionRepository repository;
  CreateComment(this.repository);

  Future<Either<Failure, PostComment>> call(String postId, String content, {String? parentCommentId}) async {
    try {
      final comment = await repository.createComment(postId, content, parentCommentId: parentCommentId);
      return Right(comment);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
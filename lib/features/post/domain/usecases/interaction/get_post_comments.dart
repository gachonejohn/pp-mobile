import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';

class GetPostComments {
  final PostInteractionRepository repository;
  GetPostComments(this.repository);

  Future<Either<Failure, List<PostComment>>> call(String postId) async {
    try {
      final comments = await repository.getPostComments(postId);
      return Right(comments);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
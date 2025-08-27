import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_like.dart';


class GetPostLikes {
  final PostInteractionRepository repository;
  GetPostLikes(this.repository);

  Future<Either<Failure, List<PostLike>>> call(String postId) async {
    try {
      final likes = await repository.getPostLikes(postId);
      return Right(likes);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
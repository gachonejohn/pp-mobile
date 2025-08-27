import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_stats.dart';

class GetPostStats {
  final PostInteractionRepository repository;
  GetPostStats(this.repository);

  Future<Either<Failure, PostStats>> call(String postId) async {
    try {
      final stats = await repository.getPostStats(postId);
      return Right(stats);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
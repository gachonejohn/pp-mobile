import 'package:dartz/dartz.dart';
import 'package:petropal/core/error/exceptions.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';

class GetPostAnalytics {
  final PostInteractionRepository repository;
  GetPostAnalytics(this.repository);

  // Updated: support optional date range
  Future<Either<Failure, Map<String, dynamic>>> call(String postId, {DateTime? startDate, DateTime? endDate}) async {
    try {
      final analytics = await repository.getPostAnalytics(postId, startDate: startDate, endDate: endDate);
      return Right(analytics);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';

class SetPrimaryImage {
  final PostRepository repository;

  SetPrimaryImage(this.repository);

  Future<Either<Failure, void>> call(String postId, int imageId) async {
    try {
      await repository.setPrimaryImage(postId, imageId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
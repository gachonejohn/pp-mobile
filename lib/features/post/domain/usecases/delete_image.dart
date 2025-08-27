import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';

class DeleteImage {
  final PostRepository repository;

  DeleteImage(this.repository);

  Future<Either<Failure, void>> call(String postId, int imageId) async {
    try {
      await repository.deleteImage(postId, imageId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
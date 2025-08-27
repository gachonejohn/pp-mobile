import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';

class UploadImages {
  final PostRepository repository;

  UploadImages(this.repository);

  Future<Either<Failure, List<PostImage>>> call(String postId, List<dynamic> images) async {
    try {
      final result = await repository.uploadImages(postId, images);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';

class UpdatePost {
  final PostRepository repository;

  UpdatePost(this.repository);

  Future<Either<Failure, Post>> call({
    required String postId,
    String? title,
    String? description,
    String? categorySlug,
    String? location,
    List<dynamic> images = const [], // <-- updated type
    List<int>? removeImages,
    required String price,
  }) async {
    try {
      final result = await repository.updatePost(
        postId: postId,
        title: title,
        description: description,
        categorySlug: categorySlug,
        location: location,
        images: images, // <-- updated type
        removeImages: removeImages,
        price: price,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
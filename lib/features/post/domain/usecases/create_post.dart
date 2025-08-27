import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';

class CreatePost {
  final PostRepository repository;

  CreatePost(this.repository);

  Future<Either<Failure, Post>> call({
    required String title,
    required String description,
    required String categorySlug,
    required String location,
    required String price,
    List<dynamic> images = const [], // <-- updated type
  }) async {
    try {
      final result = await repository.createPost(
        title: title,
        description: description,
        categorySlug: categorySlug,
        location: location,
        price: price,
        images: images, // <-- updated type
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
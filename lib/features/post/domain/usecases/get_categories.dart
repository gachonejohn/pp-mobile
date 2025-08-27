import 'package:dartz/dartz.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../../../core/error/failures.dart';
import '../entities/post.dart';

class GetCategories {
  final PostRepository repository;

  GetCategories(this.repository);

  Future<Either<Failure, List<Category>>> call() async {
    try {
      final result = await repository.getCategories();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
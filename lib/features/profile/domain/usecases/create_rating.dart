// lib/features/profile/domain/usecases/create_rating.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/rating.dart';
import '../repositories/profile_repository.dart';

class CreateRating implements UseCase<Rating, CreateRatingParams> {
  final ProfileRepository repository;

  CreateRating(this.repository);

  @override
  Future<Either<Failure, Rating>> call(CreateRatingParams params) async {
    return await repository.createRating(
      ratedUserId: params.ratedUserId,
      ratingCount: params.ratingCount,
      reviewContent: params.reviewContent,
    );
  }
}

class CreateRatingParams extends Equatable {
  final String ratedUserId;
  final int ratingCount;
  final String? reviewContent;

  const CreateRatingParams({
    required this.ratedUserId,
    required this.ratingCount,
    this.reviewContent,
  });

  @override
  List<Object?> get props => [ratedUserId, ratingCount, reviewContent];
}
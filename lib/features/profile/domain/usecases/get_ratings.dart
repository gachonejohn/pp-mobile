// lib/features/profile/domain/usecases/get_ratings.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/rating.dart';
import '../repositories/profile_repository.dart';

class GetRatings implements UseCase<List<Rating>, GetRatingsParams> {
  final ProfileRepository repository;

  GetRatings(this.repository);

  @override
  Future<Either<Failure, List<Rating>>> call(GetRatingsParams params) async {
    return await repository.getRatings(params.accId);
  }
}

class GetRatingsParams extends Equatable {
  final String? accId;

  const GetRatingsParams({this.accId});

  @override
  List<Object?> get props => [accId];
}
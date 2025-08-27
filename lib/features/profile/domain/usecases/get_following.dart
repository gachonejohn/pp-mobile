// lib/features/profile/domain/usecases/get_following.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/follow.dart';
import '../repositories/profile_repository.dart';

class GetFollowing implements UseCase<List<Follow>, GetFollowingParams> {
  final ProfileRepository repository;

  GetFollowing(this.repository);

  @override
  Future<Either<Failure, List<Follow>>> call(GetFollowingParams params) async {
    return await repository.getFollowing(params.accId);
  }
}

class GetFollowingParams extends Equatable {
  final String? accId;

  const GetFollowingParams({this.accId});

  @override
  List<Object?> get props => [accId];
}

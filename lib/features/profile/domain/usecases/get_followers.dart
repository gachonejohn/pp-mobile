// lib/features/profile/domain/usecases/get_followers.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/follow.dart';
import '../repositories/profile_repository.dart';

class GetFollowers implements UseCase<List<Follow>, GetFollowersParams> {
  final ProfileRepository repository;

  GetFollowers(this.repository);

  @override
  Future<Either<Failure, List<Follow>>> call(GetFollowersParams params) async {
    return await repository.getFollowers(params.accId);
  }
}

class GetFollowersParams extends Equatable {
  final String? accId;

  const GetFollowersParams({this.accId});

  @override
  List<Object?> get props => [accId];
}
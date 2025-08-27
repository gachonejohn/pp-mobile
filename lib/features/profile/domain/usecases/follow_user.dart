// lib/features/profile/domain/usecases/follow_user.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/profile_repository.dart';

class FollowUser implements UseCase<String, FollowUserParams> {
  final ProfileRepository repository;

  FollowUser(this.repository);

  @override
  Future<Either<Failure, String>> call(FollowUserParams params) async {
    return await repository.followUser(params.accId);
  }
}

class FollowUserParams extends Equatable {
  final String accId;

  const FollowUserParams({required this.accId});

  @override
  List<Object> get props => [accId];
}
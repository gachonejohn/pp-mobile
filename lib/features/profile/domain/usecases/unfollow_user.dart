// lib/features/profile/domain/usecases/unfollow_user.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/profile_repository.dart';

class UnfollowUser implements UseCase<String, UnfollowUserParams> {
  final ProfileRepository repository;

  UnfollowUser(this.repository);

  @override
  Future<Either<Failure, String>> call(UnfollowUserParams params) async {
    return await repository.unfollowUser(params.accId);
  }
}

class UnfollowUserParams extends Equatable {
  final String accId;

  const UnfollowUserParams({required this.accId});

  @override
  List<Object> get props => [accId];
}
// lib/features/profile/domain/usecases/check_follow_status.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/profile_repository.dart';

class CheckFollowStatus implements UseCase<bool, CheckFollowStatusParams> {
  final ProfileRepository repository;

  CheckFollowStatus(this.repository);

  @override
  Future<Either<Failure, bool>> call(CheckFollowStatusParams params) async {
    return await repository.checkFollowStatus(params.accId);
  }
}

class CheckFollowStatusParams extends Equatable {
  final String accId;

  const CheckFollowStatusParams({required this.accId});

  @override
  List<Object> get props => [accId];
}
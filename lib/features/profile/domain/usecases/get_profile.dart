// lib/features/profile/domain/usecases/get_profile.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/account.dart';
import '../repositories/profile_repository.dart';

class GetProfile implements UseCase<Account, GetProfileParams> {
  final ProfileRepository repository;

  GetProfile(this.repository);

  @override
  Future<Either<Failure, Account>> call(GetProfileParams params) async {
    return await repository.getProfile(params.accId);
  }
}

class GetProfileParams extends Equatable {
  final String? accId;

  const GetProfileParams({this.accId});

  @override
  List<Object?> get props => [accId];
}
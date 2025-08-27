// lib/features/profile/domain/usecases/get_profile_stats.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_stats.dart';
import '../repositories/profile_repository.dart';

class GetProfileStats implements UseCase<ProfileStats, GetProfileStatsParams> {
  final ProfileRepository repository;

  GetProfileStats(this.repository);

  @override
  Future<Either<Failure, ProfileStats>> call(GetProfileStatsParams params) async {
    return await repository.getProfileStats(params.accId);
  }
}

class GetProfileStatsParams extends Equatable {
  final String? accId;

  const GetProfileStatsParams({this.accId});

  @override
  List<Object?> get props => [accId];
}
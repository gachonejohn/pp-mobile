
// lib/features/profile/domain/usecases/update_profile.dart
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateProfile implements UseCase<UserProfile, UpdateProfileParams> {
  final ProfileRepository repository;

  UpdateProfile(this.repository);

  @override
  Future<Either<Failure, UserProfile>> call(UpdateProfileParams params) async {
    return await repository.updateProfile(params.profileData);
  }
}

class UpdateProfileParams extends Equatable {
  final Map<String, dynamic> profileData;

  const UpdateProfileParams({required this.profileData});

  @override
  List<Object> get props => [profileData];
}
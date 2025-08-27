// lib/features/profile/domain/usecases/upload_profile_assets.dart
import 'package:dartz/dartz.dart';
import 'package:petropal/core/usecases/profile_usecase.dart';
import 'dart:io';
import '../../../../core/error/failures.dart';
import '../repositories/profile_repository.dart';

class UploadProfileAssets implements ProfileUseCase<Map<String, String>, UploadProfileAssetsParams> {
  final ProfileRepository repository;

  UploadProfileAssets(this.repository);

  @override
  Future<Either<Failure, Map<String, String>>> call(UploadProfileAssetsParams params) async {
    return await repository.uploadProfileAssets(
      profilePicture: params.profilePicture,
      backgroundPicture: params.backgroundPicture,
    );
  }
}

class UploadProfileAssetsParams {
  final File? profilePicture;
  final File? backgroundPicture;

  UploadProfileAssetsParams({
    this.profilePicture,
    this.backgroundPicture,
  });
}
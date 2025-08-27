// lib/features/profile/domain/usecases/upload_profile_assets_web.dart
import 'package:dartz/dartz.dart';
import 'package:petropal/core/usecases/profile_usecase.dart';
import 'dart:typed_data';
import '../../../../core/error/failures.dart';
import '../repositories/profile_repository.dart';

class UploadProfileAssetsWeb implements ProfileUseCase<Map<String, String>, UploadProfileAssetsWebParams> {
  final ProfileRepository repository;

  UploadProfileAssetsWeb(this.repository);

  @override
  Future<Either<Failure, Map<String, String>>> call(UploadProfileAssetsWebParams params) async {
    return await repository.uploadProfileAssetsWeb(
      profilePictureBytes: params.profilePictureBytes,
      backgroundPictureBytes: params.backgroundPictureBytes,
      profilePictureName: params.profilePictureName,
      backgroundPictureName: params.backgroundPictureName,
    );
  }
}

class UploadProfileAssetsWebParams {
  final Uint8List? profilePictureBytes;
  final Uint8List? backgroundPictureBytes;
  final String? profilePictureName;
  final String? backgroundPictureName;

  UploadProfileAssetsWebParams({
    this.profilePictureBytes,
    this.backgroundPictureBytes,
    this.profilePictureName,
    this.backgroundPictureName,
  });
}
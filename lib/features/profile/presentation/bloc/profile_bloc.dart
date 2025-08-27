// lib/features/profile/presentation/bloc/profile_bloc.dart - FIXED VERSION

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:io';
import 'dart:typed_data';
import '../../domain/entities/account.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/profile_stats.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/get_profile_stats.dart';
import '../../domain/usecases/upload_profile_assets.dart';
import '../../domain/usecases/upload_profile_assets_web.dart';

// Events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class GetProfileEvent extends ProfileEvent {
  final String? accId;

  const GetProfileEvent({this.accId});

  @override
  List<Object?> get props => [accId];
}

class UpdateProfileEvent extends ProfileEvent {
  final Map<String, dynamic> profileData;

  const UpdateProfileEvent({required this.profileData});

  @override
  List<Object> get props => [profileData];
}

class GetProfileStatsEvent extends ProfileEvent {
  final String? accId;

  const GetProfileStatsEvent({this.accId});

  @override
  List<Object?> get props => [accId];
}

class UploadProfileAssetsEvent extends ProfileEvent {
  final File? profilePicture;
  final File? backgroundPicture;

  const UploadProfileAssetsEvent({
    this.profilePicture,
    this.backgroundPicture,
  });

  @override
  List<Object?> get props => [profilePicture, backgroundPicture];
}

class UploadProfileAssetsWebEvent extends ProfileEvent {
  final Uint8List? profilePictureBytes;
  final Uint8List? backgroundPictureBytes;
  final String? profilePictureName;
  final String? backgroundPictureName;

  const UploadProfileAssetsWebEvent({
    this.profilePictureBytes,
    this.backgroundPictureBytes,
    this.profilePictureName,
    this.backgroundPictureName,
  });

  @override
  List<Object?> get props => [
    profilePictureBytes,
    backgroundPictureBytes,
    profilePictureName,
    backgroundPictureName,
  ];
}

class ToggleEditModeEvent extends ProfileEvent {
  final bool isEditMode;

  const ToggleEditModeEvent({required this.isEditMode});

  @override
  List<Object> get props => [isEditMode];
}

class ResetProfileEvent extends ProfileEvent {}

// States
abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Account account;
  final ProfileStats? stats;
  final bool isEditMode;
  final bool isOwnProfile;

  const ProfileLoaded({
    required this.account,
    this.stats,
    this.isEditMode = false,
    this.isOwnProfile = false,
  });

  ProfileLoaded copyWith({
    Account? account,
    ProfileStats? stats,
    bool? isEditMode,
    bool? isOwnProfile,
  }) {
    return ProfileLoaded(
      account: account ?? this.account,
      stats: stats ?? this.stats,
      isEditMode: isEditMode ?? this.isEditMode,
      isOwnProfile: isOwnProfile ?? this.isOwnProfile,
    );
  }

  @override
  List<Object?> get props => [account, stats, isEditMode, isOwnProfile];
}

class ProfileUpdateLoading extends ProfileState {}

class ProfileUpdateSuccess extends ProfileState {
  final UserProfile updatedProfile;

  const ProfileUpdateSuccess({required this.updatedProfile});

  @override
  List<Object> get props => [updatedProfile];
}

class ProfileAssetUploadLoading extends ProfileState {}

class ProfileAssetUploadSuccess extends ProfileState {
  final Map<String, String> uploadResult;

  const ProfileAssetUploadSuccess({required this.uploadResult});

  @override
  List<Object> get props => [uploadResult];
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError({required this.message});

  @override
  List<Object> get props => [message];
}

// BLoC
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfile getProfile;
  final UpdateProfile updateProfile;
  final GetProfileStats getProfileStats;
  final UploadProfileAssets uploadProfileAssets;
  final UploadProfileAssetsWeb uploadProfileAssetsWeb;

  ProfileBloc({
    required this.getProfile,
    required this.updateProfile,
    required this.getProfileStats,
    required this.uploadProfileAssets,
    required this.uploadProfileAssetsWeb,
  }) : super(ProfileInitial()) {
    on<GetProfileEvent>(_onGetProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<GetProfileStatsEvent>(_onGetProfileStats);
    on<UploadProfileAssetsEvent>(_onUploadProfileAssets);
    on<UploadProfileAssetsWebEvent>(_onUploadProfileAssetsWeb);
    on<ToggleEditModeEvent>(_onToggleEditMode);
    on<ResetProfileEvent>(_onResetProfile);
  }

  Future<void> _onGetProfile(
    GetProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final result = await getProfile(GetProfileParams(accId: event.accId));

    result.fold(
      (failure) => emit(ProfileError(message: failure.message)),
      (account) {
        final isOwnProfile = event.accId == null;
        emit(ProfileLoaded(
          account: account,
          isOwnProfile: isOwnProfile,
        ));

        add(GetProfileStatsEvent(accId: event.accId));
      },
    );
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileUpdateLoading());

    final result = await updateProfile(
      UpdateProfileParams(profileData: event.profileData),
    );

    result.fold(
      (failure) => emit(ProfileError(message: failure.message)),
      (updatedProfile) {
        emit(ProfileUpdateSuccess(updatedProfile: updatedProfile));
        add(const GetProfileEvent());
      },
    );
  }

  Future<void> _onGetProfileStats(
    GetProfileStatsEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final result = await getProfileStats(
      GetProfileStatsParams(accId: event.accId),
    );

    result.fold(
      (failure) {
        if (state is! ProfileLoaded) {
          emit(ProfileError(message: failure.message));
        }
      },
      (stats) {
        if (state is ProfileLoaded) {
          final currentState = state as ProfileLoaded;
          emit(currentState.copyWith(stats: stats));
        }
      },
    );
  }

  Future<void> _onUploadProfileAssets(
    UploadProfileAssetsEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileAssetUploadLoading());

    final result = await uploadProfileAssets(
      UploadProfileAssetsParams(
        profilePicture: event.profilePicture,
        backgroundPicture: event.backgroundPicture,
      ),
    );

    result.fold(
      (failure) => emit(ProfileError(message: failure.message)),
      (uploadResult) {
        emit(ProfileAssetUploadSuccess(uploadResult: uploadResult));
        add(const GetProfileEvent());
      },
    );
  }

  Future<void> _onUploadProfileAssetsWeb(
    UploadProfileAssetsWebEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileAssetUploadLoading());

    final result = await uploadProfileAssetsWeb(
      UploadProfileAssetsWebParams(
        profilePictureBytes: event.profilePictureBytes,
        backgroundPictureBytes: event.backgroundPictureBytes,
        profilePictureName: event.profilePictureName,
        backgroundPictureName: event.backgroundPictureName,
      ),
    );

    result.fold(
      (failure) => emit(ProfileError(message: failure.message)),
      (uploadResult) {
        emit(ProfileAssetUploadSuccess(uploadResult: uploadResult));
        add(const GetProfileEvent());
      },
    );
  }

  Future<void> _onToggleEditMode(
    ToggleEditModeEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileLoaded) {
      final currentState = state as ProfileLoaded;
      emit(currentState.copyWith(isEditMode: event.isEditMode));
    }
  }

  Future<void> _onResetProfile(
    ResetProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileInitial());
  }
}
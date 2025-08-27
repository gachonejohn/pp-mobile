// lib/features/profile/domain/entities/user_profile.dart
import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String profileId;
  final String userId;
  final String? companyName;
  final String? profilePicture;
  final String? backgroundPicture;
  final String? aboutBio;
  final String? location;
  final String? country;
  final String? city;
  final List<String> interests;
  final String languagePreference;
  final bool isOmc;
  final String? verificationBadge;
  final List<String> verificationDocuments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.profileId,
    required this.userId,
    this.companyName,
    this.profilePicture,
    this.backgroundPicture,
    this.aboutBio,
    this.location,
    this.country,
    this.city,
    this.interests = const [],
    this.languagePreference = 'en',
    this.isOmc = false,
    this.verificationBadge,
    this.verificationDocuments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  UserProfile copyWith({
    String? profileId,
    String? userId,
    String? companyName,
    String? profilePicture,
    String? backgroundPicture,
    String? aboutBio,
    String? location,
    String? country,
    String? city,
    List<String>? interests,
    String? languagePreference,
    bool? isOmc,
    String? verificationBadge,
    List<String>? verificationDocuments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      profileId: profileId ?? this.profileId,
      userId: userId ?? this.userId,
      companyName: companyName ?? this.companyName,
      profilePicture: profilePicture ?? this.profilePicture,
      backgroundPicture: backgroundPicture ?? this.backgroundPicture,
      aboutBio: aboutBio ?? this.aboutBio,
      location: location ?? this.location,
      country: country ?? this.country,
      city: city ?? this.city,
      interests: interests ?? this.interests,
      languagePreference: languagePreference ?? this.languagePreference,
      isOmc: isOmc ?? this.isOmc,
      verificationBadge: verificationBadge ?? this.verificationBadge,
      verificationDocuments: verificationDocuments ?? this.verificationDocuments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        profileId,
        userId,
        companyName,
        profilePicture,
        backgroundPicture,
        aboutBio,
        location,
        country,
        city,
        interests,
        languagePreference,
        isOmc,
        verificationBadge,
        verificationDocuments,
        createdAt,
        updatedAt,
      ];
}

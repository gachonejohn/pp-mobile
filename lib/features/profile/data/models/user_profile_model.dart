// lib/features/profile/data/models/user_profile_model.dart - FIXED VERSION
import '../../domain/entities/user_profile.dart';

class UserProfileModel extends UserProfile {
  const UserProfileModel({
    required String profileId,
    required String userId,
    String? companyName,
    String? profilePicture,
    String? backgroundPicture,
    String? aboutBio,
    String? location,
    String? country,
    String? city,
    List<String> interests = const [],
    String languagePreference = 'en',
    bool isOmc = false,
    String? verificationBadge,
    List<String> verificationDocuments = const [],
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : super(
          profileId: profileId,
          userId: userId,
          companyName: companyName,
          profilePicture: profilePicture,
          backgroundPicture: backgroundPicture,
          aboutBio: aboutBio,
          location: location,
          country: country,
          city: city,
          interests: interests,
          languagePreference: languagePreference,
          isOmc: isOmc,
          verificationBadge: verificationBadge,
          verificationDocuments: verificationDocuments,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      profileId: json['profile_id']?.toString() ?? '',
      userId: json['user']?.toString() ?? '',
      
      // FIXED: Safe null handling with proper null checks
      companyName: json['company_name'] != null ? json['company_name'] as String : null,
      profilePicture: json['profile_picture'] != null ? json['profile_picture'] as String : null,
      backgroundPicture: json['background_picture'] != null ? json['background_picture'] as String : null,
      aboutBio: json['about_bio'] != null ? json['about_bio'] as String : null,
      location: json['location'] != null ? json['location'] as String : null,
      country: json['country'] != null ? json['country'] as String : null,
      city: json['city'] != null ? json['city'] as String : null,
      
      // FIXED: Safe list handling
      interests: json['interest'] != null 
          ? List<String>.from(json['interest'] as List? ?? [])
          : [],
          
      // FIXED: Safe string handling with defaults
      languagePreference: json['language_preference'] != null 
          ? json['language_preference'] as String 
          : 'en',
          
      // FIXED: Safe boolean handling
      isOmc: json['is_omc'] != null ? json['is_omc'] as bool : false,
      
      // FIXED: Safe nullable string handling
      verificationBadge: json['verification_badge'] != null 
          ? json['verification_badge'] as String 
          : null,
          
      // FIXED: Safe list handling
      verificationDocuments: json['verification_documents'] != null
          ? List<String>.from(json['verification_documents'] as List? ?? [])
          : [],
          
      // FIXED: Safe DateTime parsing
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      'user': userId,
      'company_name': companyName,
      'profile_picture': profilePicture,
      'background_picture': backgroundPicture,
      'about_bio': aboutBio,
      'location': location,
      'country': country,
      'city': city,
      'interest': interests,
      'language_preference': languagePreference,
      'is_omc': isOmc,
      'verification_badge': verificationBadge,
      'verification_documents': verificationDocuments,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  UserProfileModel copyWith({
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
    return UserProfileModel(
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
}
// lib/features/profile/data/models/account_model.dart - FIXED VERSION
import '../../domain/entities/account.dart';
import '../../domain/entities/user_profile.dart';
import 'user_profile_model.dart';

class AccountModel extends Account {
  const AccountModel({
    required String accId,
    required String email,
    required String fullName,
    String? phone,
    bool isVerified = false,
    required DateTime createdAt,
    required DateTime updatedAt,
    UserProfileModel? profile,
    int followersCount = 0,
    int followingCount = 0,
    int ratingsCount = 0,
    double averageRating = 0.0,
  }) : super(
          accId: accId,
          email: email,
          fullName: fullName,
          phone: phone,
          isVerified: isVerified,
          createdAt: createdAt,
          updatedAt: updatedAt,
          profile: profile,
          followersCount: followersCount,
          followingCount: followingCount,
          ratingsCount: ratingsCount,
          averageRating: averageRating,
        );

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      // FIXED: Safe string handling
      accId: json['acc_id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      
      // FIXED: Safe nullable string handling
      phone: json['phone'] != null ? json['phone'] as String : null,
      
      // FIXED: Safe boolean handling
      isVerified: json['is_verified'] != null ? json['is_verified'] as bool : false,
      
      // FIXED: Safe DateTime parsing
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
          
      // FIXED: Safe profile parsing
      profile: json['profile'] != null
          ? UserProfileModel.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
          
      // FIXED: Safe integer handling
      followersCount: json['followers_count'] != null 
          ? (json['followers_count'] as num).toInt() 
          : 0,
      followingCount: json['following_count'] != null 
          ? (json['following_count'] as num).toInt() 
          : 0,
      ratingsCount: json['ratings_count'] != null 
          ? (json['ratings_count'] as num).toInt() 
          : 0,
          
      // FIXED: Safe double handling
      averageRating: json['average_rating'] != null 
          ? (json['average_rating'] as num).toDouble() 
          : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'acc_id': accId,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'profile': profile != null ? (profile as UserProfileModel).toJson() : null,
      'followers_count': followersCount,
      'following_count': followingCount,
      'ratings_count': ratingsCount,
      'average_rating': averageRating,
    };
  }

  @override
  AccountModel copyWith({
    String? accId,
    String? email,
    String? fullName,
    String? phone,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserProfile? profile,
    int? followersCount,
    int? followingCount,
    int? ratingsCount,
    double? averageRating,
  }) {
    return AccountModel(
      accId: accId ?? this.accId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profile: profile as UserProfileModel? ?? this.profile as UserProfileModel?,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      averageRating: averageRating ?? this.averageRating,
    );
  }
}
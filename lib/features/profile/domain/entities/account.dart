// lib/features/profile/domain/entities/account.dart
import 'package:equatable/equatable.dart';
import 'package:petropal/features/profile/domain/entities/user_profile.dart';

class Account extends Equatable {
  final String accId;
  final String email;
  final String fullName;
  final String? phone;
  final bool isVerified;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserProfile? profile;
  final int followersCount;
  final int followingCount;
  final int ratingsCount;
  final double averageRating;

  const Account({
    required this.accId,
    required this.email,
    required this.fullName,
    this.phone,
    this.isVerified = false,
    required this.createdAt,
    required this.updatedAt,
    this.profile,
    this.followersCount = 0,
    this.followingCount = 0,
    this.ratingsCount = 0,
    this.averageRating = 0.0,
  });

  Account copyWith({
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
    return Account(
      accId: accId ?? this.accId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profile: profile ?? this.profile,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      averageRating: averageRating ?? this.averageRating,
    );
  }

  @override
  List<Object?> get props => [
        accId,
        email,
        fullName,
        phone,
        isVerified,
        createdAt,
        updatedAt,
        profile,
        followersCount,
        followingCount,
        ratingsCount,
        averageRating,
      ];
}
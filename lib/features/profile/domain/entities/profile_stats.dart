// lib/features/profile/domain/entities/profile_stats.dart
import 'package:equatable/equatable.dart';

class ProfileStats extends Equatable {
  final int followersCount;
  final int followingCount;
  final int ratingsCount;
  final double averageRating;
  final int totalReviews;
  final bool verificationStatus;
  final bool isOmc;

  const ProfileStats({
    this.followersCount = 0,
    this.followingCount = 0,
    this.ratingsCount = 0,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.verificationStatus = false,
    this.isOmc = false,
  });

  ProfileStats copyWith({
    int? followersCount,
    int? followingCount,
    int? ratingsCount,
    double? averageRating,
    int? totalReviews,
    bool? verificationStatus,
    bool? isOmc,
  }) {
    return ProfileStats(
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isOmc: isOmc ?? this.isOmc,
    );
  }

  @override
  List<Object> get props => [
        followersCount,
        followingCount,
        ratingsCount,
        averageRating,
        totalReviews,
        verificationStatus,
        isOmc,
      ];
}
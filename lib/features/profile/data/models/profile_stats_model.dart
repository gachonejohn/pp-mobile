// lib/features/profile/data/models/profile_stats_model.dart
import '../../domain/entities/profile_stats.dart';

class ProfileStatsModel extends ProfileStats {
  const ProfileStatsModel({
    int followersCount = 0,
    int followingCount = 0,
    int ratingsCount = 0,
    double averageRating = 0.0,
    int totalReviews = 0,
    bool verificationStatus = false,
    bool isOmc = false,
  }) : super(
          followersCount: followersCount,
          followingCount: followingCount,
          ratingsCount: ratingsCount,
          averageRating: averageRating,
          totalReviews: totalReviews,
          verificationStatus: verificationStatus,
          isOmc: isOmc,
        );

  factory ProfileStatsModel.fromJson(Map<String, dynamic> json) {
    return ProfileStatsModel(
      followersCount: json['followers_count'] as int? ?? 0,
      followingCount: json['following_count'] as int? ?? 0,
      ratingsCount: json['ratings_count'] as int? ?? 0,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      verificationStatus: json['verification_status'] as bool? ?? false,
      isOmc: json['is_omc'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'followers_count': followersCount,
      'following_count': followingCount,
      'ratings_count': ratingsCount,
      'average_rating': averageRating,
      'total_reviews': totalReviews,
      'verification_status': verificationStatus,
      'is_omc': isOmc,
    };
  }

  ProfileStatsModel copyWith({
    int? followersCount,
    int? followingCount,
    int? ratingsCount,
    double? averageRating,
    int? totalReviews,
    bool? verificationStatus,
    bool? isOmc,
  }) {
    return ProfileStatsModel(
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      isOmc: isOmc ?? this.isOmc,
    );
  }
}
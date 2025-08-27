// lib/features/profile/data/models/follow_model.dart
import '../../domain/entities/follow.dart';
import 'account_model.dart';

class FollowModel extends Follow {
  const FollowModel({
    required String followId,
    required AccountModel follower,
    required AccountModel following,
    required DateTime createdAt,
  }) : super(
          followId: followId,
          follower: follower,
          following: following,
          createdAt: createdAt,
        );

  factory FollowModel.fromJson(Map<String, dynamic> json) {
    return FollowModel(
      followId: json['follow_id'] as String,
      follower: AccountModel.fromJson(json['follower_info'] as Map<String, dynamic>),
      following: AccountModel.fromJson(json['following_info'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'follow_id': followId,
      'follower_info': (follower as AccountModel).toJson(),
      'following_info': (following as AccountModel).toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Note: Follow entity doesn't have copyWith method, so we don't override it
  FollowModel copyWith({
    String? followId,
    AccountModel? follower,
    AccountModel? following,
    DateTime? createdAt,
  }) {
    return FollowModel(
      followId: followId ?? this.followId,
      follower: follower ?? this.follower as AccountModel,
      following: following ?? this.following as AccountModel,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
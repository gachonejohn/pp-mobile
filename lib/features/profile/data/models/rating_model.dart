// lib/features/profile/data/models/rating_model.dart
import '../../domain/entities/rating.dart';
import '../../domain/entities/account.dart';
import 'account_model.dart';

class RatingModel extends Rating {
  const RatingModel({
    required String ratingId,
    required AccountModel rater,
    required int ratingCount,
    String? reviewContent,
    String status = 'active',
    required DateTime createdAt,
  }) : super(
          ratingId: ratingId,
          rater: rater,
          ratingCount: ratingCount,
          reviewContent: reviewContent,
          status: status,
          createdAt: createdAt,
        );

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      ratingId: json['rating_id'] as String,
      rater: AccountModel.fromJson(json['rater_info'] as Map<String, dynamic>),
      ratingCount: json['rating_count'] as int,
      reviewContent: json['review_content'] as String?,
      status: json['status'] as String? ?? 'active',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating_id': ratingId,
      'rater_info': (rater as AccountModel).toJson(),
      'rating_count': ratingCount,
      'review_content': reviewContent,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  RatingModel copyWith({
    String? ratingId,
    Account? rater, // Use Account type from parent, not AccountModel
    int? ratingCount,
    String? reviewContent,
    String? status,
    DateTime? createdAt,
  }) {
    return RatingModel(
      ratingId: ratingId ?? this.ratingId,
      rater: rater as AccountModel? ?? this.rater as AccountModel,
      ratingCount: ratingCount ?? this.ratingCount,
      reviewContent: reviewContent ?? this.reviewContent,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Add a model-specific copyWith method if you need it
  RatingModel copyWithModel({
    String? ratingId,
    AccountModel? rater,
    int? ratingCount,
    String? reviewContent,
    String? status,
    DateTime? createdAt,
  }) {
    return RatingModel(
      ratingId: ratingId ?? this.ratingId,
      rater: rater ?? this.rater as AccountModel,
      ratingCount: ratingCount ?? this.ratingCount,
      reviewContent: reviewContent ?? this.reviewContent,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
// lib/features/profile/domain/entities/rating.dart
import 'package:equatable/equatable.dart';
import 'package:petropal/features/profile/domain/entities/account.dart';

class Rating extends Equatable {
  final String ratingId;
  final Account rater;
  final int ratingCount;
  final String? reviewContent;
  final String status;
  final DateTime createdAt;

  const Rating({
    required this.ratingId,
    required this.rater,
    required this.ratingCount,
    this.reviewContent,
    this.status = 'active',
    required this.createdAt,
  });

  Rating copyWith({
    String? ratingId,
    Account? rater,
    int? ratingCount,
    String? reviewContent,
    String? status,
    DateTime? createdAt,
  }) {
    return Rating(
      ratingId: ratingId ?? this.ratingId,
      rater: rater ?? this.rater,
      ratingCount: ratingCount ?? this.ratingCount,
      reviewContent: reviewContent ?? this.reviewContent,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        ratingId,
        rater,
        ratingCount,
        reviewContent,
        status,
        createdAt,
      ];
}

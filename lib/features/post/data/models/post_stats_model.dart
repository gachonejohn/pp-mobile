import '../../domain/entities/post_stats.dart';

class PostStatsModel extends PostStats {
  const PostStatsModel({
    required super.postId,
    required super.likesCount,
    required super.viewsCount,
    required super.commentsCount,
    required super.totalCommentsCount,
    required super.isLiked,
  });

  factory PostStatsModel.fromJson(Map<String, dynamic> json) {
    return PostStatsModel(
      postId: json['post_id'] ?? '',
      likesCount: json['likes_count'] ?? 0,
      viewsCount: json['views_count'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
      totalCommentsCount: json['total_comments_count'] ?? 0,
      isLiked: json['is_liked'] ?? false,
    );
  }
}

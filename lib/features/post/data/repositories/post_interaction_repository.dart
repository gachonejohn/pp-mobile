import 'package:petropal/features/post/domain/entities/post_like.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';
import 'package:petropal/features/post/data/models/post_stats_model.dart';
import 'package:petropal/features/post/domain/entities/post_share.dart';

/// Repository interface for post interactions (likes, comments, stats, analytics)
abstract class PostInteractionRepository {
  Future<List<PostLike>> getPostLikes(String postId);
  Future<bool> togglePostLike(String postId);

  Future<List<PostComment>> getPostComments(String postId);
  Future<PostComment> createComment(String postId, String content,
      {String? parentCommentId});
  Future<bool> toggleCommentLike(String commentId);
  Future<PostComment> updateComment(String commentId, String newContent);
  Future<void> deleteComment(String commentId);

  Future<PostStatsModel> getPostStats(String postId);

  // Updated: support optional date ranges for analytics
  Future<Map<String, dynamic>> getPostAnalytics(String postId, {DateTime? startDate, DateTime? endDate});
  Future<PostShare> sharePost(
      String postId, String shareMethod, String message);
  Future<Map<String, dynamic>> getPostShareAnalytics(String postId, {DateTime? startDate, DateTime? endDate});
}
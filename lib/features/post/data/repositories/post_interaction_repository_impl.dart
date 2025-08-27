import 'package:petropal/core/network/dio_client.dart';
import 'package:petropal/features/post/data/datasources/post_remote_datasource.dart';
import 'package:petropal/features/post/data/models/post_stats_model.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';
import 'package:petropal/features/post/domain/entities/post_like.dart';
import 'package:petropal/features/post/domain/entities/post_share.dart';

class PostInteractionRepositoryImpl implements PostInteractionRepository {
  final PostRemoteDataSource remoteDataSource;

  PostInteractionRepositoryImpl({required this.remoteDataSource, required PostRemoteDataSource remote, required DioClient dioClient});

  @override
  Future<List<PostLike>> getPostLikes(String postId) =>
      remoteDataSource.getPostLikes(postId);

  @override
  Future<bool> togglePostLike(String postId) =>
      remoteDataSource.togglePostLike(postId);

  @override
  Future<List<PostComment>> getPostComments(String postId) =>
      remoteDataSource.getPostComments(postId);

  @override
  Future<PostComment> createComment(String postId, String content, {String? parentCommentId}) =>
      remoteDataSource.createComment(postId, content, parentCommentId: parentCommentId);

  @override
  Future<bool> toggleCommentLike(String commentId) =>
      remoteDataSource.toggleCommentLike(commentId);

  @override
  Future<PostComment> updateComment(String commentId, String newContent) =>
      remoteDataSource.updateComment(commentId, newContent);

  @override
  Future<void> deleteComment(String commentId) =>
      remoteDataSource.deleteComment(commentId);

  @override
  Future<PostStatsModel> getPostStats(String postId) =>
      remoteDataSource.getPostStats(postId);

  @override
  Future<Map<String, dynamic>> getPostAnalytics(String postId, {DateTime? startDate, DateTime? endDate}) =>
      remoteDataSource.getPostAnalytics(postId, startDate: startDate, endDate: endDate);

  @override
  Future<PostShare> sharePost(String postId, String shareMethod, String message) =>
      remoteDataSource.sharePost(postId, shareMethod, message);

  @override
  Future<Map<String, dynamic>> getPostShareAnalytics(String postId, {DateTime? startDate, DateTime? endDate}) =>
      remoteDataSource.getPostShareAnalytics(postId, startDate: startDate, endDate: endDate);
}
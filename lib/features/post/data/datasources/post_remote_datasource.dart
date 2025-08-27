import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:petropal/core/network/dio_client.dart';
import 'package:petropal/features/post/data/models/category_model.dart';
import 'package:petropal/features/post/data/models/post_comment_model.dart';
import 'package:petropal/features/post/data/models/post_like_model.dart';
import 'package:petropal/features/post/data/models/post_share_model.dart';
import 'package:petropal/features/post/data/models/post_stats_model.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';
import 'package:petropal/features/post/domain/entities/post_like.dart';
import 'package:petropal/features/post/domain/entities/post_share.dart';
import 'package:petropal/features/post/domain/entities/post_stats.dart';
import '../models/post_model.dart';
import '../../domain/entities/post.dart';

abstract class PostRemoteDataSource {
  Future<void> recordPostView(String postId);
  Future<Map<String, dynamic>> getPostShareAnalytics(String postId, {DateTime? startDate, DateTime? endDate});
  Future<List<Category>> getCategories();
  Future<List<Post>> getPosts({String? category, String? location, String? search});
  Future<List<Post>> getMyPosts();
  Future<Post> getPostDetail(String postId);
  Future<Post> createPost({
    required String title,
    required String description,
    required String categorySlug,
    required String location,
    List<dynamic>? images,
    required String price,
  });
  Future<Post> updatePost({
    required String postId,
    String? title,
    String? description,
    String? categorySlug,
    String? location,
    List<dynamic>? images,
    List<int>? removeImages,
    required String price,
  });
  Future<void> deletePost(String postId);
  Future<List<PostImage>> uploadImages(String postId, List<dynamic> images);
  Future<void> deleteImage(String postId, int imageId);
  Future<void> setPrimaryImage(String postId, int imageId);

  // Post Interaction
  Future<List<PostLike>> getPostLikes(String postId);
  Future<bool> togglePostLike(String postId);
  Future<List<PostComment>> getPostComments(String postId);
  Future<PostComment> createComment(String postId, String content, {String? parentCommentId});
  Future<bool> toggleCommentLike(String commentId);
  Future<PostComment> updateComment(String commentId, String newContent);
  Future<void> deleteComment(String commentId);
  Future<PostStatsModel> getPostStats(String postId);
  Future<Map<String, dynamic>> getPostAnalytics(String postId, {DateTime? startDate, DateTime? endDate});
  Future<PostShare> sharePost(String postId, String shareMethod, String message);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final DioClient dioClient;

  PostRemoteDataSourceImpl({required this.dioClient});

  // Add LOG: Print analytics response from backend
  @override
  Future<Map<String, dynamic>> getPostAnalytics(String postId, {DateTime? startDate, DateTime? endDate}) async {
    final query = <String, dynamic>{};
    if (startDate != null && endDate != null) {
      query['start_date'] = DateFormat('yyyy-MM-dd').format(startDate);
      query['end_date'] = DateFormat('yyyy-MM-dd').format(endDate);
    }
    final response = await dioClient.get(
      '/posts/$postId/analytics/',
      queryParameters: query,
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  // LOG for getMyPosts (to see what posts are loaded as "my posts")
  @override
  Future<List<Post>> getMyPosts() async {
    final response = await dioClient.get('/posts/my-posts/');
    final data = response.data;
    if (data == null || data['results'] == null) return [];
    final results = data['results'] as List<dynamic>? ?? [];
    return results.map((e) => PostModel.fromJson(e)).toList();
  }

  // LOG for getPosts (optional, not essential for this analytics bug)
  @override
  Future<List<Post>> getPosts({String? category, String? location, String? search}) async {
    final query = <String, dynamic>{};
    if (category != null) query['category'] = category;
    if (location != null) query['location'] = location;
    if (search != null) query['search'] = search;
    final response = await dioClient.get('/posts/', queryParameters: query);
    final data = response.data;
    if (data == null || data['results'] == null) return [];
    final results = data['results'] as List<dynamic>? ?? [];
    return results.map((e) => PostModel.fromJson(e)).toList();
  }

  // Everything else unchanged

  Future<Map<String, dynamic>> getPostShareAnalytics(String postId,
      {DateTime? startDate, DateTime? endDate}) async {
    final query = <String, dynamic>{};
    if (startDate != null && endDate != null) {
      query['start_date'] = DateFormat('yyyy-MM-dd').format(startDate);
      query['end_date'] = DateFormat('yyyy-MM-dd').format(endDate);
    }
    final response = await dioClient.get(
      '/posts/$postId/share-analytics/',
      queryParameters: query,
    );
    return response.data['data'] as Map<String, dynamic>;
  }

  @override
  Future<void> recordPostView(String postId) async {
    try {
      await dioClient.post('/posts/$postId/view/');
    } catch (e, stack) {
      print('Error in recordPostView: $e');
      print(stack);
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    final response = await dioClient.get('/post-categories/');
    final data = response.data['results'] as List<dynamic>;
    return data.map((e) => CategoryModel.fromJson(e).toEntity()).toList();
  }

  @override
  Future<Post> getPostDetail(String postId) async {
    final response = await dioClient.get('/posts/$postId/');
    final data = response.data;
    final post = PostModel.fromJson(data);
    return post;
  }

  @override
  Future<Post> createPost({
    required String title,
    required String description,
    required String categorySlug,
    required String location,
    required String price,
    List<dynamic>? images,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('title', title));
    formData.fields.add(MapEntry('description', description));
    formData.fields.add(MapEntry('category', categorySlug));
    formData.fields.add(MapEntry('location', location));
    formData.fields.add(MapEntry('price', price));
    if (images != null && images.isNotEmpty) {
      for (final image in images) {
        MultipartFile file;
        if (image is File) {
          file = await MultipartFile.fromFile(image.path, filename: image.path.split('/').last);
        } else if (image is Uint8List) {
          file = MultipartFile.fromBytes(image, filename: 'web_upload.jpg');
        } else {
          continue;
        }
        formData.files.add(MapEntry('images', file));
      }
    }
    final response = await dioClient.post('/posts/create/', data: formData);
    final data = response.data['data'];
    final post = PostModel.fromJson(data);
    return post;
  }

  @override
  Future<Post> updatePost({
    required String postId,
    String? title,
    String? description,
    String? categorySlug,
    String? location,
    List<dynamic>? images,
    List<int>? removeImages,
    required String price,
  }) async {
    final formData = FormData();
    if (title != null) formData.fields.add(MapEntry('title', title));
    if (description != null) formData.fields.add(MapEntry('description', description));
    if (categorySlug != null) formData.fields.add(MapEntry('category', categorySlug));
    if (location != null) formData.fields.add(MapEntry('location', location));
    formData.fields.add(MapEntry('price', price));
    if (images != null && images.isNotEmpty) {
      for (final image in images) {
        MultipartFile file;
        if (image is File) {
          file = await MultipartFile.fromFile(image.path, filename: image.path.split('/').last);
        } else if (image is Uint8List) {
          file = MultipartFile.fromBytes(image, filename: 'web_upload.jpg');
        } else {
          continue;
        }
        formData.files.add(MapEntry('images', file));
      }
    }
    if (removeImages != null && removeImages.isNotEmpty) {
      formData.fields.add(MapEntry('remove_images', removeImages.join(',')));
    }
    final response = await dioClient.put('/posts/$postId/update/', data: formData);
    final data = response.data['data'];
    final post = PostModel.fromJson(data);
    return post;
  }

  @override
  Future<void> deletePost(String postId) async {
    await dioClient.delete('/posts/$postId/delete/');
  }

  @override
  Future<List<PostImage>> uploadImages(String postId, List<dynamic> images) async {
    final formData = FormData();
    for (final image in images) {
      MultipartFile file;
      if (image is File) {
        file = await MultipartFile.fromFile(image.path, filename: image.path.split('/').last);
      } else if (image is Uint8List) {
        file = MultipartFile.fromBytes(image, filename: 'web_upload.jpg');
      } else {
        continue;
      }
      formData.files.add(MapEntry('image', file));
    }
    final response = await dioClient.post('/posts/$postId/upload-images/', data: formData);
    final data = response.data['data'] as List<dynamic>;
    final imagesList = data.map((e) => PostImageModel.fromJson(e)).toList();
    return imagesList;
  }

  @override
  Future<void> deleteImage(String postId, int imageId) async {
    await dioClient.delete('/posts/$postId/images/$imageId/delete/');
  }

  @override
  Future<void> setPrimaryImage(String postId, int imageId) async {
    await dioClient.patch('/posts/$postId/images/$imageId/set-primary/');
  }

  @override
  Future<List<PostLike>> getPostLikes(String postId) async {
    final response = await dioClient.get('/posts/$postId/likes/');
    final likesData = response.data['data']['likes'] as List;
    return likesData.map((e) => PostLikeModel.fromJson(e)).toList();
  }

  @override
  Future<bool> togglePostLike(String postId) async {
    final response = await dioClient.post('/posts/$postId/like/');
    return response.data['is_liked'] as bool;
  }

  @override
  Future<List<PostComment>> getPostComments(String postId) async {
    final response = await dioClient.get('/posts/$postId/comments/');
    final commentsData = response.data['data']['comments'] as List;
    return commentsData.map((e) => PostCommentModel.fromJson(e)).toList();
  }

  @override
  Future<PostComment> createComment(String postId, String content, {String? parentCommentId}) async {
    final payload = {
      'content': content,
      if (parentCommentId != null) 'parent': parentCommentId,
    };
    final response = await dioClient.post('/posts/$postId/comments/create/', data: payload);
    return PostCommentModel.fromJson(response.data['data']);
  }

  @override
  Future<bool> toggleCommentLike(String commentId) async {
    final response = await dioClient.post('/comments/$commentId/like/');
    return response.data['is_liked'] as bool;
  }

  @override
  Future<PostComment> updateComment(String commentId, String newContent) async {
    final payload = {'content': newContent};
    final response = await dioClient.put('/comments/$commentId/update/', data: payload);
    return PostCommentModel.fromJson(response.data['data']);
  }

  @override
  Future<void> deleteComment(String commentId) async {
    await dioClient.delete('/comments/$commentId/delete/');
  }

  @override
  Future<PostStatsModel> getPostStats(String postId) async {
    final response = await dioClient.get('/posts/$postId/stats/');
    final data = response.data['data'];
    if (data['post_id'] == null) {
      data['post_id'] = postId;
    }
    return PostStatsModel.fromJson(data);
  }

  @override
  Future<PostShare> sharePost(String postId, String shareMethod, String message) async {
    final response = await dioClient.post(
      '/posts/$postId/share/',
      data: {
        'share_method': shareMethod,
        'message': message,
      },
    );
    final data = response.data;
    return PostShareModel.fromJson(data, method: shareMethod);
  }
}
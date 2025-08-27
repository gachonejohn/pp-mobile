import 'package:petropal/features/post/data/datasources/post_remote_datasource.dart';
import 'package:petropal/features/post/data/repositories/post_repository.dart';
import '../../domain/entities/post.dart';
import '../models/category_model.dart';
import '../models/post_model.dart';

class PostRepositoryImpl implements PostRepository {
  final PostRemoteDataSource remoteDataSource;

  PostRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Category>> getCategories() => remoteDataSource.getCategories();

  @override
  Future<List<Post>> getPosts({String? category, String? location, String? search}) =>
      remoteDataSource.getPosts(category: category, location: location, search: search);

  @override
  Future<List<Post>> getMyPosts() => remoteDataSource.getMyPosts();

  @override
  Future<Post> getPostDetail(String postId) => remoteDataSource.getPostDetail(postId);

  @override
  Future<Post> createPost({
    required String title,
    required String description,
    required String categorySlug,
    required String location,
    required String price,
    List<dynamic> images = const [], // <-- updated type
  }) =>
      remoteDataSource.createPost(
        title: title,
        description: description,
        categorySlug: categorySlug,
        location: location,
        price: price,
        images: images, // <-- updated type
      );

  @override
  Future<Post> updatePost({
    required String postId,
    String? title,
    String? description,
    String? categorySlug,
    String? location,
    List<dynamic> images = const [], // <-- updated type
    List<int>? removeImages,
    required String price,
  }) =>
      remoteDataSource.updatePost(
        postId: postId,
        title: title,
        description: description,
        categorySlug: categorySlug,
        location: location,
        images: images, // <-- updated type
        removeImages: removeImages,
        price: price,
      );

  @override
  Future<void> deletePost(String postId) => remoteDataSource.deletePost(postId);

  @override
Future<List<PostImage>> uploadImages(String postId, List<dynamic> images) =>
  remoteDataSource.uploadImages(postId, images);

  @override
  Future<void> deleteImage(String postId, int imageId) => remoteDataSource.deleteImage(postId, imageId);

  @override
  Future<void> setPrimaryImage(String postId, int imageId) =>
      remoteDataSource.setPrimaryImage(postId, imageId);
}
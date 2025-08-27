import '../models/category_model.dart';
import '../models/post_model.dart';
import '../../domain/entities/post.dart';

abstract class PostRepository {
  Future<List<Category>> getCategories();
  Future<List<Post>> getPosts({String? category, String? location, String? search});
  Future<List<Post>> getMyPosts();
  Future<Post> getPostDetail(String postId);
  Future<Post> createPost({
    required String title,
    required String description,
    required String categorySlug,
    required String location,
    required String price,
    List<dynamic> images, // <-- updated type
  });
  Future<Post> updatePost({
    required String postId,
    String? title,
    String? description,
    String? categorySlug,
    String? location,
    List<dynamic> images, // <-- updated type
    List<int>? removeImages,
    required String price,
  });
  Future<void> deletePost(String postId);
  Future<List<PostImage>> uploadImages(String postId, List<dynamic> images); // <-- updated type
  Future<void> deleteImage(String postId, int imageId);
  Future<void> setPrimaryImage(String postId, int imageId);
}
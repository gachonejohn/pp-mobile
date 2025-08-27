import 'package:petropal/features/post/data/models/category_model.dart';
import '../../domain/entities/post.dart';

// PostModel extends Post for JSON mapping and API conversion.
class PostModel extends Post {
  const PostModel({
    required super.postId,
    required super.title,
    required super.description,
    required super.category,
    required super.location,
    required super.images,
    required super.isActive,
    required super.createdAt,
    required super.updatedAt,
    super.price,
    required super.userId,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    // Handle category
    final categoryJson = json['category'];
    Category category;
    if (categoryJson is Map<String, dynamic>) {
      category = CategoryModel.fromJson(categoryJson).toEntity();
    } else {
      category = const Category(
        id: '',
        name: 'Unknown',
        slug: '',
        isActive: false,
      );
    }

    // Handle images
    List<PostImage> images = [];
    if (json['images'] is List) {
      images = (json['images'] as List)
          .map((e) => PostImageModel.fromJson(e as Map<String, dynamic>).toEntity())
          .toList();
    }
    if (images.isEmpty && json['primary_image'] != null) {
      images = [
        PostImageModel.fromPrimaryJson(json['primary_image'] as Map<String, dynamic>).toEntity()
      ];
    }

    // Robust userId extraction (handles user_id, user, owner_id, etc)
    String userId = '';
    if (json.containsKey('user_id')) {
      userId = json['user_id'] ?? '';
    } else if (json.containsKey('user')) {
      final userVal = json['user'];
      if (userVal is String) {
        userId = userVal;
      } else if (userVal is Map && userVal['id'] != null) {
        userId = userVal['id'].toString();
      }
    } else if (json.containsKey('owner_id')) {
      userId = json['owner_id'] ?? '';
    }

    return PostModel(
      postId: json['post_id'] as String? ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: category,
      location: json['location'] ?? '',
      images: images,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      price: json['price'],
      userId: userId,
    );
  }
}

class PostImageModel extends PostImage {
  const PostImageModel({
    required super.id,
    required super.imageUrl,
    required super.isPrimary,
    required super.order,
  });

  factory PostImageModel.fromJson(Map<String, dynamic> json) {
    return PostImageModel(
      id: json['id'] ?? 0,
      imageUrl: json['image'] ?? json['image_url'] ?? '',
      isPrimary: json['is_primary'] ?? false,
      order: json['order'] ?? 0,
    );
  }

  factory PostImageModel.fromPrimaryJson(Map<String, dynamic> json) {
    return PostImageModel(
      id: json['id'] ?? 0,
      imageUrl: json['image_url'] ?? '',
      isPrimary: json['is_primary'] ?? false,
      order: json['order'] ?? 0,
    );
  }

  // This is the crucial fix: Add this method!
  PostImage toEntity() {
    return PostImage(
      id: id,
      imageUrl: imageUrl,
      isPrimary: isPrimary,
      order: order,
    );
  }
}
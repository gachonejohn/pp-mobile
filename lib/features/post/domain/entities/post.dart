import 'package:equatable/equatable.dart';

class Post extends Equatable {
  final String postId;
  final String title;
  final String description;
  final Category category;
  final String location;
  final List<PostImage> images;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? price;
  final String userId; // <-- This is correct, keep here.

  const Post({
    required this.postId,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.images,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.price,
    required this.userId, // <-- This is correct.
  });

  @override
  List<Object?> get props => [
    postId, title, description, category, location, images, userId, isActive, createdAt, updatedAt, price
  ];

  get userName => null;     // You can implement or remove if not used.
  get likesCount => null;
  get commentsCount => null;
  get viewsCount => null;
  get comments => null;
}

class PostImage extends Equatable {
  final int id;
  final String imageUrl;
  final bool isPrimary;
  final int order;

  const PostImage({
    required this.id,
    required this.imageUrl,
    required this.isPrimary,
    required this.order,
  });

  @override
  List<Object?> get props => [id, imageUrl, isPrimary, order];
}

class Category extends Equatable {
  final String id; // Changed from int to String for API PK
  final String name;
  final String slug;
  final bool isActive;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, name, slug, isActive];
}
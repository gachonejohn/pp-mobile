import 'package:petropal/features/post/domain/entities/post.dart';

class CategoryModel {
  final String categoryId;
  final String name;
  final String slug;
  final String description;
  final bool isActive;

  const CategoryModel({
    required this.categoryId,
    required this.name,
    required this.slug,
    required this.description,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic>? json) {
    final catId = json?['category_id'] ?? '';
    if (catId == '' || catId == '0') {
      return const CategoryModel(
        categoryId: '',
        name: 'Unknown',
        slug: '',
        description: '',
        isActive: false,
      );
    }
    return CategoryModel(
      categoryId: catId,
      name: json?['name'] ?? '',
      slug: json?['slug'] ?? '',
      description: json?['description'] ?? '',
      isActive: json?['is_active'] ?? true,
    );
  }

  // Convert to domain entity Category (id is a String here as well)
  Category toEntity() => Category(
        id: categoryId, // Make sure your Category entity uses String id!
        name: name,
        slug: slug,
        isActive: isActive,
      );

  @override
  String toString() => 'CategoryModel($categoryId, $name, $slug, $isActive)';
}
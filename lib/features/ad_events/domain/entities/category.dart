import 'package:equatable/equatable.dart';

class Category extends Equatable {
  final String categoryId;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;
  final int order;

  const Category({
    required this.categoryId,
    required this.name,
    required this.slug,
    this.description,
    required this.isActive,
    required this.order,
  });

  @override
  List<Object?> get props => [categoryId, name, slug, description, isActive, order];
}
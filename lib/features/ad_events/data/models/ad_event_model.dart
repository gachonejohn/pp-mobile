import 'package:equatable/equatable.dart';
import '../../domain/entities/ad_event.dart';
import '../../domain/entities/category.dart';

class CategoryModel extends Equatable {
  final String categoryId;
  final String name;
  final String slug;
  final String? description;
  final bool isActive;
  final int order;

  const CategoryModel({
    required this.categoryId,
    required this.name,
    required this.slug,
    this.description,
    required this.isActive,
    required this.order,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        categoryId: json['category_id'],
        name: json['name'],
        slug: json['slug'],
        description: json['description'],
        isActive: json['is_active'],
        order: json['order'],
      );

  Category toEntity() {
    return Category(
      categoryId: categoryId,
      name: name,
      slug: slug,
      description: description,
      isActive: isActive,
      order: order,
    );
  }

  @override
  List<Object?> get props => [categoryId, name, slug, description, isActive, order];
}

class AdEventModel extends Equatable {
  final String adEventId;
  final String title;
  final String type;
  final String typeDisplay;
  final CategoryModel? category;
  final String? bannerImage;
  final String? location;
  final String? startDate;
  final String? endDate;
  final String status;
  final String statusDisplay;
  final String? link;
  final bool isFeatured;
  final bool isActive;
  final bool isUpcoming;
  final bool isExpired;
  final String createdAt;
  final String updatedAt;
  final String? description;

  const AdEventModel({
    required this.adEventId,
    required this.title,
    required this.type,
    required this.typeDisplay,
    required this.category,
    this.bannerImage,
    this.location,
    this.startDate,
    this.endDate,
    required this.status,
    required this.statusDisplay,
    this.link,
    required this.isFeatured,
    required this.isActive,
    required this.isUpcoming,
    required this.isExpired,
    required this.createdAt,
    required this.updatedAt,
    this.description,
  });

  factory AdEventModel.fromJson(Map<String, dynamic> json) => AdEventModel(
        adEventId: json['ad_event_id'],
        title: json['title'],
        type: json['type'],
        typeDisplay: json['type_display'],
        category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
        bannerImage: json['banner_image'],
        location: json['location'],
        startDate: json['start_date'],
        endDate: json['end_date'],
        status: json['status'],
        statusDisplay: json['status_display'],
        link: json['link'],
        isFeatured: json['is_featured'],
        isActive: json['is_active'],
        isUpcoming: json['is_upcoming'],
        isExpired: json['is_expired'],
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
        description: json['description'],
      );

  AdEvent toEntity() {
    return AdEvent(
      adEventId: adEventId,
      title: title,
      type: type,
      typeDisplay: typeDisplay,
      category: category?.toEntity(),
      bannerImage: bannerImage,
      location: location,
      startDate: startDate,
      endDate: endDate,
      status: status,
      statusDisplay: statusDisplay,
      link: link,
      isFeatured: isFeatured,
      isActive: isActive,
      isUpcoming: isUpcoming,
      isExpired: isExpired,
      createdAt: createdAt,
      updatedAt: updatedAt,
      description: description,
    );
  }

  @override
  List<Object?> get props => [
        adEventId,
        title,
        type,
        typeDisplay,
        category,
        bannerImage,
        location,
        startDate,
        endDate,
        status,
        statusDisplay,
        link,
        isFeatured,
        isActive,
        isUpcoming,
        isExpired,
        createdAt,
        updatedAt,
        description,
      ];
}
import 'package:equatable/equatable.dart';
import 'category.dart';

class AdEvent extends Equatable {
  final String adEventId;
  final String title;
  final String type;
  final String typeDisplay;
  final Category? category;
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

  const AdEvent({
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
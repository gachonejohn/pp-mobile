import 'package:equatable/equatable.dart';
import '../../domain/entities/post.dart';

abstract class PostEvent extends Equatable {
  const PostEvent();

  @override
  List<Object?> get props => [];
}

class FetchPosts extends PostEvent {
  final String? category;
  final String? location;
  final String? search;

  const FetchPosts({this.category, this.location, this.search});

  @override
  List<Object?> get props => [category, location, search];
}

class FetchPostDetail extends PostEvent {
  final String postId;
  const FetchPostDetail(this.postId);

  @override
  List<Object?> get props => [postId];
}



class FetchMyPosts extends PostEvent {
  const FetchMyPosts();
}

class CreatePostEvent extends PostEvent {
  final String title;
  final String description;
  final String categorySlug;
  final String location;
  final String price;
  final List images;
  const CreatePostEvent({
    required this.title,
    required this.description,
    required this.categorySlug,
    required this.location,
    required this.price,
    this.images = const [],
  });

  @override
  List<Object?> get props => [title, description, categorySlug, location, price, images];
}

class UpdatePostEvent extends PostEvent {
  final String postId;
  final String? title;
  final String? description;
  final String? categorySlug;
  final String? location;
  final List images;
  final List<int>? removeImages;
  final String? price;
  const UpdatePostEvent({
    required this.postId,
    this.title,
    this.description,
    this.categorySlug,
    this.location,
    this.images = const [],
    this.removeImages,
    this.price,
  });

  @override
  List<Object?> get props => [
    postId, title, description, categorySlug, location, images, removeImages, price
  ];
}

class DeletePostEvent extends PostEvent {
  final String postId;
  const DeletePostEvent(this.postId);

  @override
  List<Object?> get props => [postId];
}

class UploadPostImagesEvent extends PostEvent {
  final String postId;
  final List images;
  const UploadPostImagesEvent(this.postId, this.images);

  @override
  List<Object?> get props => [postId, images];
}

class DeletePostImageEvent extends PostEvent {
  final String postId;
  final int imageId;
  const DeletePostImageEvent(this.postId, this.imageId);

  @override
  List<Object?> get props => [postId, imageId];
}

class SetPrimaryPostImageEvent extends PostEvent {
  final String postId;
  final int imageId;
  const SetPrimaryPostImageEvent(this.postId, this.imageId);

  @override
  List<Object?> get props => [postId, imageId];
}

// ---- CATEGORY EVENTS ----
class FetchCategoriesEvent extends PostEvent {
  const FetchCategoriesEvent();
}

class SelectCategoryEvent extends PostEvent {
  final String selectedCategory;
  const SelectCategoryEvent(this.selectedCategory);

  @override
  List<Object?> get props => [selectedCategory];
}
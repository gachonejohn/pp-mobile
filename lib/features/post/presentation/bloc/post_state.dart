import 'package:equatable/equatable.dart';
import '../../domain/entities/post.dart';

abstract class PostState extends Equatable {
  const PostState();

  @override
  List<Object?> get props => [];
}

class PostInitial extends PostState {}

class PostLoading extends PostState {}

class PostListLoaded extends PostState {
  final List<Post> posts;
  const PostListLoaded(this.posts);

  @override
  List<Object?> get props => [posts];
}

class PostDetailLoaded extends PostState {
  final Post post;
  const PostDetailLoaded(this.post);

  @override
  List<Object?> get props => [post];
}

class PostOperationSuccess extends PostState {
  final String message;
  const PostOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class PostOperationFailure extends PostState {
  final String error;
  const PostOperationFailure(this.error);

  @override
  List<Object?> get props => [error];
}

class PostImagesUpdated extends PostState {
  final List<PostImage> images;
  const PostImagesUpdated(this.images);

  @override
  List<Object?> get props => [images];
}

class CategoriesLoading extends PostState {}

class CategoriesLoaded extends PostState {
  final List categories; // List<Map<String, dynamic>> from backend
  final String? selectedCategory;

  const CategoriesLoaded({required this.categories, this.selectedCategory});

  @override
  List<Object?> get props => [categories, selectedCategory];
}

class CategoryError extends PostState {
  final String message;
  const CategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
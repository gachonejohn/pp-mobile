import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/post/domain/usecases/get_my_posts.dart';
import 'package:petropal/features/post/domain/usecases/get_posts.dart';
import 'package:petropal/features/post/domain/usecases/get_categories.dart';
import 'package:petropal/features/post/domain/usecases/interaction/share_post.dart';
import 'post_event.dart';
import 'post_state.dart';
import '../../domain/usecases/get_post_detail.dart';
import '../../domain/usecases/create_post.dart';
import '../../domain/usecases/update_post.dart';
import '../../domain/usecases/delete_post.dart';
import '../../domain/usecases/upload_images.dart';
import '../../domain/usecases/delete_image.dart';
import '../../domain/usecases/set_primary_image.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  final GetPosts getPosts;
  final GetPostDetail getPostDetail;
  final CreatePost createPost;
  final UpdatePost updatePost;
  final DeletePost deletePost;
  final UploadImages uploadImages;
  final DeleteImage deleteImage;
  final SetPrimaryImage setPrimaryImage;
  final GetCategories getCategories;
  final GetMyPosts getMyPosts;

  String? selectedCategory;

  PostBloc({
    required this.getPosts,
    required this.getPostDetail,
    required this.createPost,
    required this.updatePost,
    required this.deletePost,
    required this.uploadImages,
    required this.deleteImage,
    required this.setPrimaryImage,
    required this.getCategories,
    required this.getMyPosts,
    required SharePost sharePost,
  }) : super(PostInitial()) {

    on<FetchPosts>((event, emit) async {
      try {
        emit(PostLoading());
        final result = await getPosts(
          category: event.category,
          location: event.location,
          search: event.search,
        );
        result.fold(
          (failure) {
            emit(PostOperationFailure(failure.message));
          },
          (posts) {
            if (posts.isNotEmpty) {
            }
            emit(PostListLoaded(posts));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in FetchPosts: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<FetchPostDetail>((event, emit) async {
      try {
        emit(PostLoading());
        final result = await getPostDetail(event.postId);
        result.fold(
          (failure) {
            emit(PostOperationFailure(failure.message));
          },
          (post) {
            emit(PostDetailLoaded(post));
          },
        );
      } catch (e, stack) {
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<FetchMyPosts>((event, emit) async {
      try {
        emit(PostLoading());
        final result = await getMyPosts();
        result.fold(
          (failure) {
            emit(PostOperationFailure(failure.message));
          },
          (posts) {
            emit(PostListLoaded(posts));
          },
        );
      } catch (e, stack) {
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<CreatePostEvent>((event, emit) async {
      try {
        emit(PostLoading());
        final List<dynamic> imageFiles = event.images;
        final result = await createPost(
          title: event.title,
          description: event.description,
          categorySlug: event.categorySlug,
          location: event.location,
          price: event.price,
          images: imageFiles,
        );
        result.fold(
          (failure) {
            print('[Bloc] CreatePost failure: ${failure.message}');
            emit(PostOperationFailure(failure.message));
          },
          (post) {
            emit(PostDetailLoaded(post));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in CreatePostEvent: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<UpdatePostEvent>((event, emit) async {
      try {
        emit(PostLoading());
        final List<dynamic> imageFiles = event.images;
        final result = await updatePost(
          postId: event.postId,
          title: event.title,
          description: event.description,
          categorySlug: event.categorySlug,
          location: event.location,
          price: event.price ?? '',
          images: imageFiles,
          removeImages: event.removeImages,
        );
        result.fold(
          (failure) {
            print('[Bloc] UpdatePost failure: ${failure.message}');
            emit(PostOperationFailure(failure.message));
          },
          (post) {
            emit(PostDetailLoaded(post));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in UpdatePostEvent: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<DeletePostEvent>((event, emit) async {
      try {
        emit(PostLoading());
        final result = await deletePost(event.postId);
        result.fold(
          (failure) {
            print('[Bloc] DeletePost failure: ${failure.message}');
            emit(PostOperationFailure(failure.message));
          },
          (_) {
            emit(PostOperationSuccess('Post deleted successfully'));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in DeletePostEvent: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<UploadPostImagesEvent>((event, emit) async {
      try {
        emit(PostLoading());
        final List<dynamic> imageFiles = event.images;
        final result = await uploadImages(event.postId, imageFiles.whereType<File>().toList());
        result.fold(
          (failure) {
            print('[Bloc] UploadPostImages failure: ${failure.message}');
            emit(PostOperationFailure(failure.message));
          },
          (images) {
            emit(PostImagesUpdated(images));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in UploadPostImagesEvent: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<DeletePostImageEvent>((event, emit) async {
      try {
        emit(PostLoading());
        final result = await deleteImage(event.postId, event.imageId);
        result.fold(
          (failure) {
            print('[Bloc] DeletePostImage failure: ${failure.message}');
            emit(PostOperationFailure(failure.message));
          },
          (_) {
            emit(PostOperationSuccess('Image deleted successfully'));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in DeletePostImageEvent: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<SetPrimaryPostImageEvent>((event, emit) async {
      try {
        emit(PostLoading());
        final result = await setPrimaryImage(event.postId, event.imageId);
        result.fold(
          (failure) {
            print('[Bloc] SetPrimaryPostImage failure: ${failure.message}');
            emit(PostOperationFailure(failure.message));
          },
          (_) {
            emit(PostOperationSuccess('Primary image updated'));
          },
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in SetPrimaryPostImageEvent: $e\n$stack');
        emit(PostOperationFailure(e.toString()));
      }
    });

    on<FetchCategoriesEvent>((event, emit) async {
      try {
        emit(CategoriesLoading());
        final result = await getCategories();
        result.fold(
          (failure) {
            print('[Bloc] FetchCategories failure: ${failure.message}');
            emit(CategoryError(failure.message));
          },
          (categories) {
            emit(CategoriesLoaded(categories: categories, selectedCategory: selectedCategory));
          }
        );
      } catch (e, stack) {
        print('[Bloc] ERROR in FetchCategoriesEvent: $e\n$stack');
        emit(CategoryError(e.toString()));
      }
    });

    on<SelectCategoryEvent>((event, emit) {
      try {
        selectedCategory = event.selectedCategory;
        emit(CategoriesLoaded(
          categories: state is CategoriesLoaded ? (state as CategoriesLoaded).categories : [],
          selectedCategory: selectedCategory
        ));
      } catch (e, stack) {
        print('[Bloc] ERROR in SelectCategoryEvent: $e\n$stack');
        emit(CategoryError(e.toString()));
      }
    });
  }
}
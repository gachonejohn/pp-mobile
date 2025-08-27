import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/post/domain/usecases/interaction/create_comment.dart';
import 'package:petropal/features/post/domain/usecases/interaction/delete_comment.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_analytics.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_share_analytics.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_comments.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_likes.dart';
import 'package:petropal/features/post/domain/usecases/interaction/get_post_stats.dart';
import 'package:petropal/features/post/domain/usecases/interaction/share_post.dart';
import 'package:petropal/features/post/domain/usecases/interaction/toggle_comment_like.dart';
import 'package:petropal/features/post/domain/usecases/interaction/toggle_post_like.dart';
import 'package:petropal/features/post/domain/usecases/interaction/update_comment.dart';
import 'post_interaction_event.dart';
import 'post_interaction_state.dart';

class PostInteractionBloc
    extends Bloc<PostInteractionEvent, PostInteractionState> {
  final TogglePostLike togglePostLike;
  final GetPostLikes getPostLikes;
  final GetPostComments getPostComments;
  final CreateComment createComment;
  final ToggleCommentLike toggleCommentLike;
  final UpdateComment updateComment;
  final DeleteComment deleteComment;
  final GetPostStats getPostStats;
  final GetPostAnalytics getPostAnalytics;
  final GetPostShareAnalytics getPostShareAnalytics;
  final SharePost sharePost; // inject in DI

  PostInteractionBloc({
    required this.togglePostLike,
    required this.getPostLikes,
    required this.getPostComments,
    required this.createComment,
    required this.toggleCommentLike,
    required this.updateComment,
    required this.deleteComment,
    required this.getPostStats,
    required this.getPostAnalytics,
    required this.sharePost,
    required this.getPostShareAnalytics,
  }) : super(PostInteractionInitial()) {
    on<TogglePostLikeEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await togglePostLike(event.postId);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (isLiked) => emit(PostLikeUpdated(isLiked)),
      );
    });

    on<FetchPostLikesEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await getPostLikes(event.postId);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (likes) => emit(PostLikesLoaded(likes)),
      );
    });

    on<FetchPostCommentsEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await getPostComments(event.postId);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (comments) => emit(PostCommentsLoaded(comments)),
      );
    });

    on<CreateCommentEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await createComment(event.postId, event.content,
          parentCommentId: event.parentCommentId);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (comment) => emit(PostCommentCreated(comment)),
      );
    });

    on<ToggleCommentLikeEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await toggleCommentLike(event.commentId);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (isLiked) => emit(CommentLikeUpdated(isLiked)),
      );
    });

    on<UpdateCommentEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await updateComment(event.commentId, event.content);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (comment) => emit(CommentUpdated(comment)),
      );
    });

    on<DeleteCommentEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await deleteComment(event.commentId);
      result.fold(
        (failure) => emit(PostInteractionError(failure.message)),
        (_) => emit(CommentDeleted()),
      );
    });

    on<FetchPostStatsEvent>((event, emit) async {
      print('[DEBUG] Bloc: FetchPostStatsEvent for postId: ${event.postId}');
      emit(PostInteractionLoading());
      final result = await getPostStats(event.postId);
      result.fold(
        (failure) {
          print('[DEBUG] Bloc: PostStats load failed: ${failure.message}');
          emit(PostInteractionError(failure.message));
        },
        (stats) {
          print('[DEBUG] Bloc: PostStats loaded: ${stats.viewsCount}');
          emit(PostStatsLoaded(stats));
        },
      );
    });

    on<FetchPostAnalyticsEvent>((event, emit) async {
      emit(PostInteractionLoading());
      final result = await getPostAnalytics(event.postId,
          startDate: event.startDate, endDate: event.endDate);
      result.fold(
        (failure) {
          emit(PostInteractionError(failure.message));
        },
        (analytics) {
          // FIX: Ensure post_id is included in analytics map
          final analyticsWithId = Map<String, dynamic>.from(analytics);
          analyticsWithId['post_id'] = event.postId;
          emit(PostAnalyticsLoaded(analyticsWithId));
        },
      );
    });

    on<FetchPostShareAnalyticsEvent>((event, emit) async {
  emit(PostInteractionLoading());
  try {
    final data = await getPostShareAnalytics(event.postId,
        startDate: event.startDate, endDate: event.endDate);
    emit(PostShareAnalyticsLoaded(data)); // <--- DO NOT modify data here!
  } catch (e) {
    emit(PostInteractionError(e.toString()));
  }
});

    on<SharePostEvent>((event, emit) async {
      emit(PostShareLoading());
      try {
        final share =
            await sharePost(event.postId, event.shareMethod, event.message);
        emit(PostShareSuccess(share));
      } catch (e) {
        emit(PostShareError(e.toString()));
      }
    });
  }
}
import 'package:equatable/equatable.dart';
import 'package:petropal/features/post/domain/entities/post_comment.dart';
import 'package:petropal/features/post/domain/entities/post_like.dart';
import 'package:petropal/features/post/domain/entities/post_share.dart';
import 'package:petropal/features/post/domain/entities/post_stats.dart';

class PostShareAnalyticsLoaded extends PostInteractionState {
  final Map<String, dynamic> analytics;
  const PostShareAnalyticsLoaded(this.analytics);

  @override
  List<Object?> get props => [analytics];
}

abstract class PostInteractionState extends Equatable {
  const PostInteractionState();
  @override
  List<Object?> get props => [];
}

class PostInteractionInitial extends PostInteractionState {}

class PostInteractionLoading extends PostInteractionState {}

class PostLikeUpdated extends PostInteractionState {
  final bool isLiked;
  const PostLikeUpdated(this.isLiked);
  @override
  List<Object?> get props => [isLiked];
}

class PostLikesLoaded extends PostInteractionState {
  final List<PostLike> likes;
  const PostLikesLoaded(this.likes);
  @override
  List<Object?> get props => [likes];
}

class PostCommentsLoaded extends PostInteractionState {
  final List<PostComment> comments;
  const PostCommentsLoaded(this.comments);
  @override
  List<Object?> get props => [comments];
}

class PostCommentCreated extends PostInteractionState {
  final PostComment comment;
  const PostCommentCreated(this.comment);
  @override
  List<Object?> get props => [comment];
}

class CommentLikeUpdated extends PostInteractionState {
  final bool isLiked;
  const CommentLikeUpdated(this.isLiked);
  @override
  List<Object?> get props => [isLiked];
}

class CommentUpdated extends PostInteractionState {
  final PostComment comment;
  const CommentUpdated(this.comment);
  @override
  List<Object?> get props => [comment];
}

class CommentDeleted extends PostInteractionState {}

class PostStatsLoaded extends PostInteractionState {
  final PostStats stats;
  const PostStatsLoaded(this.stats);
  @override
  List<Object?> get props => [stats];
}

class PostAnalyticsLoaded extends PostInteractionState {
  final Map<String, dynamic> analytics;
  const PostAnalyticsLoaded(this.analytics);
  @override
  List<Object?> get props => [analytics];
}

class PostInteractionError extends PostInteractionState {
  final String error;
  const PostInteractionError(this.error);
  @override
  List<Object?> get props => [error];
}

// presentation/bloc/interactions/post_interaction_state.dart
class PostShareLoading extends PostInteractionState {}

class PostShareSuccess extends PostInteractionState {
  final PostShare share;
  const PostShareSuccess(this.share);

  @override
  List<Object?> get props => [share];
}

class PostShareError extends PostInteractionState {
  final String error;
  const PostShareError(this.error);

  @override
  List<Object?> get props => [error];
}

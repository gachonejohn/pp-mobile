import 'package:equatable/equatable.dart';

class FetchPostShareAnalyticsEvent extends PostInteractionEvent {
  final String postId;
  final DateTime? startDate;
  final DateTime? endDate;
  const FetchPostShareAnalyticsEvent(this.postId, {this.startDate, this.endDate});
}

abstract class PostInteractionEvent extends Equatable {
  const PostInteractionEvent();
  @override
  List<Object?> get props => [];
}

class TogglePostLikeEvent extends PostInteractionEvent {
  final String postId;
  const TogglePostLikeEvent(this.postId);
}

class FetchPostLikesEvent extends PostInteractionEvent {
  final String postId;
  const FetchPostLikesEvent(this.postId);
}

class FetchPostCommentsEvent extends PostInteractionEvent {
  final String postId;
  const FetchPostCommentsEvent(this.postId);
}

class CreateCommentEvent extends PostInteractionEvent {
  final String postId;
  final String content;
  final String? parentCommentId;
  const CreateCommentEvent(
      {required this.postId, required this.content, this.parentCommentId});
}

class ToggleCommentLikeEvent extends PostInteractionEvent {
  final String commentId;
  const ToggleCommentLikeEvent(this.commentId);
}

class UpdateCommentEvent extends PostInteractionEvent {
  final String commentId;
  final String content;
  const UpdateCommentEvent(this.commentId, this.content);
}

class DeleteCommentEvent extends PostInteractionEvent {
  final String commentId;
  const DeleteCommentEvent(this.commentId);
}

class FetchPostStatsEvent extends PostInteractionEvent {
  final String postId;
  const FetchPostStatsEvent(this.postId);
}

class FetchPostAnalyticsEvent extends PostInteractionEvent {
  final String postId;
  final DateTime? startDate;
  final DateTime? endDate;
  const FetchPostAnalyticsEvent(this.postId, {this.startDate, this.endDate});
}


// presentation/bloc/interactions/post_interaction_event.dart
class SharePostEvent extends PostInteractionEvent {
  final String postId;
  final String shareMethod;
  final String message;

  const SharePostEvent(this.postId, this.shareMethod, this.message);

  @override
  List<Object?> get props => [postId, shareMethod, message];
}

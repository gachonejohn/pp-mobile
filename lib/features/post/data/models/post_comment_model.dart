import '../../domain/entities/post_comment.dart';

class PostCommentModel extends PostComment {
  const PostCommentModel({
    required super.commentId,
    required super.content,
    required super.userName,
    required super.userEmail,
    required super.likesCount,
    required super.repliesCount,
    required super.isLiked,
    required super.isReply,
    required super.canEdit,
    required super.canDelete,
    required super.replies,
    required super.createdAt,
    required super.updatedAt,
  });

  factory PostCommentModel.fromJson(Map<String, dynamic> json) {
    return PostCommentModel(
      commentId: json['comment_id'],
      content: json['content'],
      userName: json['user_name'] ?? '',
      userEmail: json['user_email'] ?? '',
      likesCount: json['likes_count'] ?? 0,
      repliesCount: json['replies_count'] ?? 0,
      isLiked: json['is_liked'] ?? false,
      isReply: json['is_reply'] ?? false,
      canEdit: json['can_edit'] ?? false,
      canDelete: json['can_delete'] ?? false,
      replies: (json['replies'] as List? ?? [])
        .map((e) => PostCommentModel.fromJson(e as Map<String, dynamic>))
        .toList(),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
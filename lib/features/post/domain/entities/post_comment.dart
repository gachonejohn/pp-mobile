import 'package:equatable/equatable.dart';

class PostComment extends Equatable {
  final String commentId;
  final String content;
  final String userName;
  final String userEmail;
  final int likesCount;
  final int repliesCount;
  final bool isLiked;
  final bool isReply;
  final bool canEdit;
  final bool canDelete;
  final List<PostComment> replies;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PostComment({
    required this.commentId,
    required this.content,
    required this.userName,
    required this.userEmail,
    required this.likesCount,
    required this.repliesCount,
    required this.isLiked,
    required this.isReply,
    required this.canEdit,
    required this.canDelete,
    required this.replies,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    commentId, content, userName, userEmail, likesCount, repliesCount, isLiked, isReply, canEdit, canDelete, replies, createdAt, updatedAt
  ];

  get userId => null;
}
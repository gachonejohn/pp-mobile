import 'package:equatable/equatable.dart';

class PostStats extends Equatable {
  final String postId;
  final int likesCount;
  final int viewsCount;
  final int commentsCount;
  final int totalCommentsCount;
  final bool isLiked;

  const PostStats({
    required this.postId,
    required this.likesCount,
    required this.viewsCount,
    required this.commentsCount,
    required this.totalCommentsCount,
    required this.isLiked,
  });

  @override
  List<Object?> get props => [
        postId,
        likesCount,
        viewsCount,
        commentsCount,
        totalCommentsCount,
        isLiked
      ];
}

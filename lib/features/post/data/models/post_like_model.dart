import '../../domain/entities/post_like.dart';

class PostLikeModel extends PostLike {
  const PostLikeModel({
    required super.userName,
    required super.createdAt,
  });

  factory PostLikeModel.fromJson(Map<String, dynamic> json) {
    return PostLikeModel(
      userName: json['user_name'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
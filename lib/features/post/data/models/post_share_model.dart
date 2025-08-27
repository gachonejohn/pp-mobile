// data/models/post_share_model.dart
import '../../domain/entities/post_share.dart';

class PostShareModel extends PostShare {
  const PostShareModel({
    required super.shareId,
    required super.shareUrl,
    required super.sharesCount,
    required super.message,
    super.shareMethod,
  });

  factory PostShareModel.fromJson(Map<String, dynamic> json, {String? method}) {
    return PostShareModel(
      shareId: json['share_id'] ?? '',
      shareUrl: json['share_url'] ?? '',
      sharesCount: json['shares_count'] ?? 0,
      message: json['message'] ?? '',
      shareMethod: method,
    );
  }
}
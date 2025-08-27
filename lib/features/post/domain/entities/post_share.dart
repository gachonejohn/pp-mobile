// domain/entities/post_share.dart
import 'package:equatable/equatable.dart';

class PostShare extends Equatable {
  final String shareId;
  final String shareUrl;
  final int sharesCount;
  final String message;
  final String? shareMethod;

  const PostShare({
    required this.shareId,
    required this.shareUrl,
    required this.sharesCount,
    required this.message,
    this.shareMethod,
  });

  @override
  List<Object?> get props => [shareId, shareUrl, sharesCount, message, shareMethod];
}
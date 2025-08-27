// domain/usecases/share_post.dart
import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';
import 'package:petropal/features/post/domain/entities/post_share.dart';


class SharePost {
  final PostInteractionRepository repository;

  SharePost(this.repository);

  Future<PostShare> call(String postId, String shareMethod, String message) {
    return repository.sharePost(postId, shareMethod, message);
  }
}
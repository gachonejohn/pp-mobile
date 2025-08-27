import 'package:petropal/features/feed/domain/entities/post.dart';

abstract class FeedRepository {
  Future<List<Post>> getPosts();
}
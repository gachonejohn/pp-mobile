import 'package:petropal/features/post/data/repositories/post_interaction_repository.dart';

class GetPostShareAnalytics {
  final PostInteractionRepository repository;
  GetPostShareAnalytics(this.repository);

  // Updated: support optional date range
  Future<Map<String, dynamic>> call(String postId, {DateTime? startDate, DateTime? endDate}) async {
    return await repository.getPostShareAnalytics(postId, startDate: startDate, endDate: endDate);
  }
}
import '../entities/article.dart';
import '../repositories/news_repository.dart';

class GetFeaturedArticles {
  final NewsRepository repository;
  GetFeaturedArticles(this.repository);

  Future<List<Article>> call() => repository.getFeaturedArticles();
}
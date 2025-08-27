import '../entities/article.dart';
import '../repositories/news_repository.dart';

class GetArticles {
  final NewsRepository repository;
  GetArticles(this.repository);

  Future<List<Article>> call() => repository.getArticles();
}
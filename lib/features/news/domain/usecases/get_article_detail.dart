import '../entities/article.dart';
import '../repositories/news_repository.dart';

class GetArticleDetail {
  final NewsRepository repository;
  GetArticleDetail(this.repository);

  Future<Article> call(String articleId) => repository.getArticleDetail(articleId);
}
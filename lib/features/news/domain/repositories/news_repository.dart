import '../entities/article.dart';
import '../entities/category.dart';

abstract class NewsRepository {
  Future<List<Article>> getFeaturedArticles();
  Future<List<Article>> getArticles();
  Future<Article> getArticleDetail(String articleId);
  Future<List<Category>> getCategories();
}
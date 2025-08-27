import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_remote_datasource.dart';

class NewsRepositoryImpl implements NewsRepository {
  final NewsRemoteDataSource remoteDataSource;
  NewsRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Article>> getFeaturedArticles() => remoteDataSource.getFeaturedArticles();

  @override
  Future<List<Article>> getArticles() => remoteDataSource.getArticles();

  @override
  Future<Article> getArticleDetail(String articleId) => remoteDataSource.getArticleDetail(articleId);

  @override
  Future<List<Category>> getCategories() => remoteDataSource.getCategories();
}
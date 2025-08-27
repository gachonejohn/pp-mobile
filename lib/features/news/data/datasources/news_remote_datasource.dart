import 'package:dio/dio.dart';
import '../models/article_model.dart';
import '../models/category_model.dart';

abstract class NewsRemoteDataSource {
  Future<List<ArticleModel>> getFeaturedArticles();
  Future<List<ArticleModel>> getArticles();
  Future<ArticleModel> getArticleDetail(String articleId);
  Future<List<CategoryModel>> getCategories();
}

class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  final Dio dio;

  NewsRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ArticleModel>> getFeaturedArticles() async {
    final response = await dio.get('/industry-news/featured/');
    final results = response.data['results'] as List;
    final articles = results.map((e) => ArticleModel.fromJson(e)).toList();
    return articles;
  }

  @override
  Future<List<ArticleModel>> getArticles() async {
    final response = await dio.get('/industry-news/');
    final results = response.data['results'] as List;
    return results.map((e) => ArticleModel.fromJson(e)).toList();
  }

  @override
  Future<ArticleModel> getArticleDetail(String articleId) async {
    final response = await dio.get('/industry-news/$articleId/');
    return ArticleModel.fromJson(response.data);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await dio.get('/industry-news/categories/');
    final results = response.data['results'] as List;
    return results.map((e) => CategoryModel.fromJson(e)).toList();
  }
}

import 'package:petropal/features/news/domain/entities/article.dart';
import 'category_model.dart';
import 'source_model.dart';

class ArticleModel extends Article {
  const ArticleModel({
    required super.articleId,
    required super.title,
    required super.slug,
    required super.summary,
    required super.featuredImage,
    required super.category,
    required super.source,
    required super.originalUrl,
    required super.publishedAt,
    required super.viewsCount,
    required super.likesCount,
    required super.sharesCount,
    required super.readingTime,
    required super.timeAgo,
    required super.priority,
    required super.isBreaking,
    required super.country,
    required super.region,
    super.content,
    super.featuredImageCaption,
    super.videoUrl,
    super.metaDescription,
    super.metaKeywords,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      articleId: json['article_id'],
      title: json['title'],
      slug: json['slug'],
      summary: json['summary'],
      featuredImage: json['featured_image'],
      category: CategoryModel.fromJson(json['category']),
      source: SourceModel.fromJson(json['source']),
      originalUrl: json['original_url'],
      publishedAt: json['published_at'],
      viewsCount: json['views_count'] ?? 0,
      likesCount: json['likes_count'] ?? 0,
      sharesCount: json['shares_count'] ?? 0,
      readingTime: json['reading_time'] ?? 1,
      timeAgo: json['time_ago'] ?? '',
      priority: json['priority'],
      isBreaking: json['is_breaking'] ?? false,
      country: json['country'] ?? '',
      region: json['region'] ?? '',
      content: json['content'],
      featuredImageCaption: json['featured_image_caption'],
      videoUrl: json['video_url'],
      metaDescription: json['meta_description'],
      metaKeywords: json['meta_keywords'],
    );
  }
}
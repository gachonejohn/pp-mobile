import 'category.dart';
import 'source.dart';

class Article {
  final String articleId;
  final String title;
  final String slug;
  final String summary;
  final String featuredImage;
  final Category category;
  final Source source;
  final String originalUrl;
  final String publishedAt;
  final int viewsCount;
  final int likesCount;
  final int sharesCount;
  final int readingTime;
  final String timeAgo;
  final String priority;
  final bool isBreaking;
  final String country;
  final String region;

  // Optional fields for detail
  final String? content;
  final String? featuredImageCaption;
  final String? videoUrl;
  final String? metaDescription;
  final String? metaKeywords;

  const Article({
    required this.articleId,
    required this.title,
    required this.slug,
    required this.summary,
    required this.featuredImage,
    required this.category,
    required this.source,
    required this.originalUrl,
    required this.publishedAt,
    required this.viewsCount,
    required this.likesCount,
    required this.sharesCount,
    required this.readingTime,
    required this.timeAgo,
    required this.priority,
    required this.isBreaking,
    required this.country,
    required this.region,
    this.content,
    this.featuredImageCaption,
    this.videoUrl,
    this.metaDescription,
    this.metaKeywords,
  });
}
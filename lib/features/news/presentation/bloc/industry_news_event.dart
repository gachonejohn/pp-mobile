part of 'industry_news_bloc.dart';

abstract class IndustryNewsEvent extends Equatable {
  const IndustryNewsEvent();

  @override
  List<Object?> get props => [];
}

class FetchFeaturedArticles extends IndustryNewsEvent {}

class FetchAllArticles extends IndustryNewsEvent {}

class FetchArticleDetail extends IndustryNewsEvent {
  final String articleId;
  const FetchArticleDetail(this.articleId);

  @override
  List<Object?> get props => [articleId];
}
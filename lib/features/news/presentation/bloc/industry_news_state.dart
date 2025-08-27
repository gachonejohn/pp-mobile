part of 'industry_news_bloc.dart';

abstract class IndustryNewsState extends Equatable {
  const IndustryNewsState();

  @override
  List<Object?> get props => [];
}

class IndustryNewsInitial extends IndustryNewsState {}

class IndustryNewsLoading extends IndustryNewsState {}

class FeaturedArticlesLoaded extends IndustryNewsState {
  final List<Article> articles;
  const FeaturedArticlesLoaded(this.articles);

  @override
  List<Object?> get props => [articles];
}

class AllArticlesLoaded extends IndustryNewsState {
  final List<Article> articles;
  const AllArticlesLoaded(this.articles);

  @override
  List<Object?> get props => [articles];
}

class ArticleDetailLoaded extends IndustryNewsState {
  final Article article;
  const ArticleDetailLoaded(this.article);

  @override
  List<Object?> get props => [article];
}

class IndustryNewsError extends IndustryNewsState {
  final String message;
  const IndustryNewsError(this.message);

  @override
  List<Object?> get props => [message];
}
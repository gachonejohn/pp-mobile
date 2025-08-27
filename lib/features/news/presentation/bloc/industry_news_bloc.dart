import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/article.dart';
import '../../domain/usecases/get_featured_articles.dart';
import '../../domain/usecases/get_articles.dart';
import '../../domain/usecases/get_article_detail.dart';

part 'industry_news_event.dart';
part 'industry_news_state.dart';

class IndustryNewsBloc extends Bloc<IndustryNewsEvent, IndustryNewsState> {
  final GetFeaturedArticles getFeaturedArticles;
  final GetArticles getArticles;
  final GetArticleDetail getArticleDetail;

  IndustryNewsBloc({
    required this.getFeaturedArticles,
    required this.getArticles,
    required this.getArticleDetail,
  }) : super(IndustryNewsInitial()) {
    on<FetchFeaturedArticles>((event, emit) async {
      emit(IndustryNewsLoading());
      try {
        final articles = await getFeaturedArticles();
        emit(FeaturedArticlesLoaded(articles));
      } catch (e) {
        emit(IndustryNewsError(e.toString()));
      }
    });

    on<FetchAllArticles>((event, emit) async {
      emit(IndustryNewsLoading());
      try {
        final articles = await getArticles();
        emit(AllArticlesLoaded(articles));
      } catch (e) {
        emit(IndustryNewsError(e.toString()));
      }
    });

    on<FetchArticleDetail>((event, emit) async {
     
      emit(IndustryNewsLoading());
      try {
        final article = await getArticleDetail(event.articleId);
        emit(ArticleDetailLoaded(article));
      } catch (e) {
        emit(IndustryNewsError(e.toString()));
      }
    });
  }
}

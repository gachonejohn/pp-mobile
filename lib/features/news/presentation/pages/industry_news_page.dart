import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../bloc/industry_news_bloc.dart';
import 'package:petropal/app.dart'; // For routeObserver
import 'package:petropal/core/di/injection_container.dart' as di;

class IndustryNewsPage extends StatefulWidget {
  const IndustryNewsPage({super.key});

  @override
  State<IndustryNewsPage> createState() => _IndustryNewsPageState();
}

class _IndustryNewsPageState extends State<IndustryNewsPage> with RouteAware {
  late IndustryNewsBloc _bloc;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
    // Only set up _bloc if it's already in context (after BlocProvider)
    // If not, do nothing here; event will be dispatched in BlocProvider's create
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Ensure refresh when coming back from details
    _bloc.add(FetchAllArticles());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IndustryNewsBloc>(
      create: (context) {
        _bloc = di.sl<IndustryNewsBloc>();
        _bloc.add(FetchAllArticles());
        return _bloc;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: AppColors.backgroundPrimary,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.textPrimary,
            ),
          ),
          title: const Text(
            'Industry News',
            style: AppTextStyles.h5,
          ),
        ),
        body: BlocBuilder<IndustryNewsBloc, IndustryNewsState>(
          builder: (context, state) {
            if (state is IndustryNewsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AllArticlesLoaded) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  itemCount: state.articles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final article = state.articles[index];
                    return GestureDetector(
                      onTap: () {
                        context.push('/industry-news/${article.articleId}');
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 120,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(9),
                                ),
                                image: DecorationImage(
                                  image: NetworkImage(article.featuredImage),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 4.5,
                                  right: 1.5,
                                  top: 4.5,
                                  bottom: 1.5,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        article.title,
                                        style: AppTextStyles.h6.copyWith(
                                          fontSize: 13,
                                          height: 1.2,
                                        ),
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          width: 18,
                                          height: 18,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFD9D9D9),
                                            borderRadius:
                                                BorderRadius.circular(9),
                                          ),
                                          child: (article.source.logo != null &&
                                                  article.source.logo.isNotEmpty)
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(9),
                                                  child: Image.network(
                                                    article.source.logo,
                                                    width: 18,
                                                    height: 18,
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (context, error,
                                                                stackTrace) =>
                                                            Icon(
                                                                Icons
                                                                    .broken_image,
                                                                size: 12),
                                                  ),
                                                )
                                              : const Center(
                                                  child: Text(
                                                    'Logo',
                                                    style: TextStyle(
                                                      fontSize: 7,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.black87,
                                                    ),
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            article.source.name,
                                            style: AppTextStyles.caption
                                                .copyWith(
                                              color: AppColors.primary500,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      article.timeAgo,
                                      style: AppTextStyles.caption,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            } else if (state is IndustryNewsError) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
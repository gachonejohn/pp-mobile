import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/news/presentation/bloc/industry_news_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import 'package:petropal/core/di/injection_container.dart' as di;

class IndustryNewsSection extends StatefulWidget {
  const IndustryNewsSection({super.key});

  @override
  State<IndustryNewsSection> createState() => _IndustryNewsSectionState();
}

class _IndustryNewsSectionState extends State<IndustryNewsSection> {
  @override
  Widget build(BuildContext context) {
    // Provide a new Bloc instance locally!
    return BlocProvider<IndustryNewsBloc>(
      create: (context) => di.sl<IndustryNewsBloc>()..add(FetchFeaturedArticles()),
      child: BlocBuilder<IndustryNewsBloc, IndustryNewsState>(
        builder: (context, state) {
          List<Widget> newsWidgets = [];
          if (state is FeaturedArticlesLoaded) {
            final newsItems = state.articles.take(2).toList();
            newsWidgets = List.generate(
              newsItems.length,
              (index) {
                final article = newsItems[index];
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
                        // Image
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
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: (article.source.logo != null &&
                                              article.source.logo.isNotEmpty)
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(9),
                                              child: Image.network(
                                                article.source.logo,
                                                width: 18,
                                                height: 18,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error, stackTrace) =>
                                                    Icon(Icons.broken_image, size: 12),
                                              ),
                                            )
                                          : const Center(
                                              child: Text(
                                                'Logo',
                                                style: TextStyle(
                                                  fontSize: 7,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        article.source.name,
                                        style: AppTextStyles.caption.copyWith(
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
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Industry News',
                    style: AppTextStyles.h5,
                  ),
                  TextButton(
                    onPressed: () {
                      context.push('/industry-news');
                    },
                    child: const Text(
                      'See all >',
                      style: TextStyle(
                        color: AppColors.primary500,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state is IndustryNewsLoading)
                const Center(child: CircularProgressIndicator()),
              if (state is FeaturedArticlesLoaded)
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: newsWidgets,
                ),
              if (state is IndustryNewsError)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
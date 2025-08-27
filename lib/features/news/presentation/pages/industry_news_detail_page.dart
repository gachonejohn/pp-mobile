import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../bloc/industry_news_bloc.dart';
import 'package:petropal/core/di/injection_container.dart' as di;

class IndustryNewsDetailPage extends StatelessWidget {
  final String articleId;
  const IndustryNewsDetailPage({super.key, required this.articleId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IndustryNewsBloc>(
      create: (context) => di.sl<IndustryNewsBloc>()..add(FetchArticleDetail(articleId)),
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
            } else if (state is ArticleDetailLoaded) {
              final article = state.article;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    if (article.featuredImage.isNotEmpty)
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          image: DecorationImage(
                            image: NetworkImage(article.featuredImage),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    // Title
                    Text(
                      article.title,
                      style: AppTextStyles.h5,
                    ),
                    const SizedBox(height: 8),
                    // Source & Time
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFFD9D9D9),
                          radius: 12,
                          child: (article.source.logo != null && article.source.logo.isNotEmpty)
                              ? ClipOval(
                                  child: Image.network(
                                    article.source.logo,
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: 12),
                                  ),
                                )
                              : const Text(
                                  'Logo',
                                  style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          article.source.name,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          article.timeAgo,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Summary
                    if (article.summary.isNotEmpty)
                      Text(
                        article.summary,
                        style: AppTextStyles.bodyMedium,
                      ),
                    const SizedBox(height: 12),
                    // Content
                    if (article.content?.isNotEmpty ?? false)
                      Text(
                        article.content!,
                        style: AppTextStyles.bodyMedium,
                      ),
                    const SizedBox(height: 24),
                    // Link to original source
                    if (article.originalUrl.isNotEmpty)
                      InkWell(
                        onTap: () {
                          // Use url_launcher to open the article.originalUrl if needed
                        },
                        child: Text(
                          'Read original article',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                  ],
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
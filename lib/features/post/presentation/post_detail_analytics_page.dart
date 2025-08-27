import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/core/constants/app_colors.dart';
import 'package:petropal/core/constants/app_text_styles.dart';
import 'package:petropal/features/post/data/repositories/post_interaction_repository_impl.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_event.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_state.dart';
import 'package:petropal/features/post/presentation/widgets/engagement_chart_widget.dart';
import 'package:petropal/features/post/presentation/widgets/share_analytics_widget.dart';
import 'package:petropal/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:petropal/core/di/injection_container.dart' as di;



class PostDetailAnalyticsPage extends StatefulWidget {
  final String postId;
  final String title;
  final String imageUrl;
  final int views;
  final int engagements;

  const PostDetailAnalyticsPage({
    super.key,
    required this.postId,
    required this.title,
    required this.imageUrl,
    this.views = 0,
    this.engagements = 0,
  });

  @override
  State<PostDetailAnalyticsPage> createState() =>
      _PostDetailAnalyticsPageState();
}

class _PostDetailAnalyticsPageState extends State<PostDetailAnalyticsPage> {
  DateTime _engagementStart = DateTime.now().subtract(const Duration(days: 29));
  DateTime _engagementEnd = DateTime.now();
  DateTime _shareStart = DateTime.now().subtract(const Duration(days: 6));
  DateTime _shareEnd = DateTime.now();

  Map<String, dynamic>? analytics;
  Map<String, dynamic>? shareAnalytics;

  void _fetchEngagement() {
    context.read<PostInteractionBloc>().add(FetchPostAnalyticsEvent(
      widget.postId,
      startDate: _engagementStart,
      endDate: _engagementEnd,
    ));
  }

  void _fetchShare() {
    context.read<PostInteractionBloc>().add(FetchPostShareAnalyticsEvent(
      widget.postId,
      startDate: _shareStart,
      endDate: _shareEnd,
    ));
  }

  @override
  void initState() {
    super.initState();
    _fetchEngagement();
    _fetchShare();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: _buildAppBar(context),
      body: BlocBuilder<PostInteractionBloc, PostInteractionState>(
        builder: (context, state) {
          if (state is PostAnalyticsLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => analytics = state.analytics);
            });
          }
          if (state is PostShareAnalyticsLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => shareAnalytics = state.analytics);
            });
          }

          if (state is PostAnalyticsLoaded ||
              state is PostShareAnalyticsLoaded ||
              analytics != null ||
              shareAnalytics != null) {
            final totalStats = analytics?['total_stats'] ?? {};
            final recentActivity = analytics?['recent_activity'] ?? {};
            final engagementRate = analytics?['engagement_rate'] ?? 0;
            final topCommenters = (analytics?['top_commenters'] as List?) ?? [];

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPostContent(widget.title, widget.imageUrl),
                    const SizedBox(height: 14),
                    _buildPostStats(totalStats, recentActivity, engagementRate),
                    const SizedBox(height: 14),
                    if (topCommenters.isNotEmpty)
                      _buildTopCommenters(context, topCommenters),
                    const SizedBox(height: 18),
                    if (analytics != null)
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.backgroundPrimary,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFD1D1D1),
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                        margin: const EdgeInsets.only(bottom: 18),
                        child: EngagementChartWidget(
                          trendData: (analytics!['engagement_trend'] as List)
                              .cast<Map<String, dynamic>>(),
                          title: "Engagements",
                          rangeStart: _engagementStart,
                          rangeEnd: _engagementEnd,
                          onRangeChange: (start, end) {
                            setState(() {
                              _engagementStart = start;
                              _engagementEnd = end;
                            });
                            _fetchEngagement();
                          },
                        ),
                      ),
                    if (shareAnalytics != null)
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.backgroundPrimary,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFD1D1D1),
                            width: 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 10),
                        margin: const EdgeInsets.only(bottom: 18),
                        child: ShareAnalyticsWidget(
                          shareAnalytics: shareAnalytics!,
                          rangeStart: _shareStart,
                          rangeEnd: _shareEnd,
                          onRangeChange: (start, end) {
                            setState(() {
                              _shareStart = start;
                              _shareEnd = end;
                            });
                            _fetchShare();
                          },
                        ),
                      ),
                    _buildViewPostButton(context),
                  ],
                ),
              ),
            );
          }
          if (state is PostInteractionLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PostInteractionError) {
            return Center(
                child: Text(state.error,
                    style: const TextStyle(color: AppColors.error)));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.backgroundPrimary,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: const Icon(
          Icons.arrow_back_ios,
          color: Color(0xFFFF8C00),
          size: 20,
        ),
      ),
      title: Text(
        "Top Performing posts",
        style: AppTextStyles.h3.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildPostContent(String title, String imageUrl) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 80,
            height: 80,
            color: AppColors.backgroundSecondary,
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _getFallbackImage(imageUrl);
                    },
                  )
                : _getFallbackImage(imageUrl),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.h5.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "...more",
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPostStats(
      Map totalStats, Map recentActivity, num engagementRate) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.backgroundPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD1D1D1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Total: ${totalStats['views_count'] ?? 0} views, ${totalStats['likes_count'] ?? 0} likes, ${totalStats['comments_count'] ?? 0} comments",
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "Last 30 Days: ${recentActivity['recent_views'] ?? 0} views, ${recentActivity['recent_likes'] ?? 0} likes, ${recentActivity['recent_comments'] ?? 0} comments",
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "Engagement Rate: $engagementRate%",
            style: AppTextStyles.bodySmall.copyWith(
              color: const Color(0xFFFF8C00),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCommenters(BuildContext context, List topCommenters) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.backgroundPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD1D1D1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Top Commenters",
            style: AppTextStyles.h6.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...topCommenters.map<Widget>((c) {
            final userId = c['user_id'] ?? '';
            final commentCount = c['comment_count'] ?? 0;
            final displayName = c['display_name'] ?? c['user__email'] ?? '';
            final commentText = c['comment_text'] ?? '';

            return BlocProvider<ProfileBloc>(
              key: ValueKey(userId),
              create: (context) =>
                  di.sl<ProfileBloc>()..add(GetProfileEvent(accId: userId)),
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  String companyOrFullName = displayName;
                  if (state is ProfileLoaded) {
                    final profile = state.account.profile;
                    companyOrFullName = profile?.companyName ??
                        state.account.fullName ??
                        displayName;
                  }
                  return InkWell(
                    onTap: () {
                      context.push('/profile/$userId');
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.backgroundSecondary,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFD1D1D1)),
                      ),
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 6),
                      child: Row(
                        children: [
                          const Icon(Icons.person,
                              color: Color(0xFFFF8C00), size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  companyOrFullName,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (commentText.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 1.0),
                                    child: Text(
                                      commentText,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                Text(
                                  'Comments: $commentCount',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios,
                              size: 14, color: Color(0xFFD1D1D1)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildViewPostButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 14),
      child: OutlinedButton(
        onPressed: () {
          context.push('/posts/${widget.postId}');
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFFF8C00)),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Text(
          'View Post',
          style: AppTextStyles.buttonLarge.copyWith(
            color: const Color(0xFFFF8C00),
          ),
        ),
      ),
    );
  }

  Widget _getFallbackImage(String imageUrl) {
    if (imageUrl.contains('post1.png') || imageUrl.contains('post2.jpg')) {
      return Container(
        color: AppColors.backgroundSecondary,
        child: Icon(
          Icons.local_gas_station,
          size: 36,
          color: const Color(0xFFFF8C00),
        ),
      );
    } else {
      return Container(
        color: AppColors.backgroundSecondary,
        child: const Icon(
          Icons.image,
          size: 36,
          color: Color(0xFFD1D1D1),
        ),
      );
    }
  }
}
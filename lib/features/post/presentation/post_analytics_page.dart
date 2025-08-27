import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_event.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_event.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';

class PostAnalyticsPage extends StatefulWidget {
  const PostAnalyticsPage({super.key});

  @override
  State<PostAnalyticsPage> createState() => _PostAnalyticsPageState();
}

class _PostAnalyticsPageState extends State<PostAnalyticsPage> {
  Map<String, int> _postViews = {};
  Map<String, Map<String, dynamic>> _postAnalytics = {};
  Set<String> _requestedAnalytics = {};

  @override
  void initState() {
    super.initState();
    context.read<PostBloc>().add(const FetchMyPosts());
  }

  void _fetchAnalyticsForPosts(List posts) {
    final bloc = context.read<PostInteractionBloc>();
    for (var post in posts) {
      if (!_requestedAnalytics.contains(post.postId)) {
        bloc.add(FetchPostAnalyticsEvent(post.postId));
        _requestedAnalytics.add(post.postId);
      }
    }
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: const Icon(
          Icons.arrow_back_ios,
          color: Colors.black,
          size: 20,
        ),
      ),
      title: const Text(
        "Analytics",
        style: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w500,
          fontSize: 20,
          height: 1.25,
          letterSpacing: -0.41,
          color: Color(0xFF323232),
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildContentPerformance(Map<String, int> postViews) {
    // Removed totalImpressions line and text
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Content Performance",
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            height: 1.25,
            letterSpacing: -0.41,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTopPerformingPosts(
      List posts, Map<String, int> postViews, BuildContext context) {
    final sortedPosts = List.of(posts)
      ..sort((a, b) =>
          (postViews[b.postId] ?? 0).compareTo(postViews[a.postId] ?? 0));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Top Performing posts",
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 20,
            height: 1.25,
            letterSpacing: -0.41,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          "Based on impressions gained from july 10,2023, 2025",
          style: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w400,
            fontSize: 14,
            height: 1.25,
            letterSpacing: -0.41,
            color: Color(0xFF6C7278),
          ),
        ),
        ...sortedPosts.map((post) {
          final analytics = _postAnalytics[post.postId] ?? {};
          final totalStats = analytics['total_stats'] ?? {};
          final views = totalStats['views_count'] ?? 0;
          return Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: _buildPostCard(
              context: context,
              companyName: post.category?.name ?? '',
              timePosted: '3w',
              imageUrl: post.images != null && post.images.isNotEmpty
                  ? post.images[0].imageUrl
                  : '',
              title: post.title ?? '',
              impressions: views,
              post: post,
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildPostCard({
    required BuildContext context,
    required String companyName,
    required String timePosted,
    required String imageUrl,
    required String title,
    required int impressions,
    required dynamic post,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD1D1D1)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Text(
                  companyName,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    height: 1.4,
                    letterSpacing: -0.01,
                    color: Colors.black,
                  ),
                ),
                const Text(
                  " posted this. ",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  timePosted,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    height: 1.4,
                    letterSpacing: -0.01,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 90,
                    height: 90,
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
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                          height: 1.25,
                          color: Colors.black,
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
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 1,
            color: const Color(0xFFE6E7EB),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "$impressions Impression",
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    height: 1.25,
                    letterSpacing: -0.41,
                    color: Color(0xFFFF8C00),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    context.push('/posts/analytics/detail', extra: {
                      'postId': post.postId,
                      'title': title,
                      'imageUrl': imageUrl,
                      'views': impressions,
                      'engagements': post.commentsCount ?? 0,
                    });
                  },
                  child: const Text(
                    "View analytics",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      height: 1.25,
                      letterSpacing: -0.41,
                      color: Color(0xFFFF8C00),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getFallbackImage(String imageUrl) {
    if (imageUrl.contains('post1.png') || imageUrl.contains('post2.png')) {
      return Container(
        color: Colors.grey[200],
        child: Icon(
          Icons.local_gas_station,
          size: 40,
          color: Colors.red[800],
        ),
      );
    } else if (imageUrl.contains('post3.png')) {
      return Container(
        color: Colors.grey[200],
        child: Icon(
          Icons.solar_power,
          size: 40,
          color: Colors.amber[700],
        ),
      );
    } else {
      return Container(
        color: Colors.grey[200],
        child: const Icon(
          Icons.image,
          size: 40,
          color: Colors.grey,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F3F7),
      appBar: _buildAppBar(context),
      body: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state is PostLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PostListLoaded) {
            final posts = state.posts;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _fetchAnalyticsForPosts(posts);
            });

            return BlocListener<PostInteractionBloc, PostInteractionState>(
              listener: (context, interactionState) {
                if (interactionState is PostAnalyticsLoaded) {
                  setState(() {
                    // Use views from analytics endpoint!
                    final totalStats = interactionState.analytics['total_stats'] ?? {};
                    _postAnalytics[interactionState.analytics['post_id'] ?? ''] =
                        interactionState.analytics;
                    final postId = interactionState.analytics['post_id'] ?? '';
                    final views = totalStats['views_count'] ?? 0;
                    if (postId.isNotEmpty) {
                      _postViews[postId] = views;
                    }
                  });
                }
              },
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildContentPerformance(_postViews),
                      const SizedBox(height: 32),
                      _buildTopPerformingPosts(
                          posts, _postViews, context),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          }
          if (state is PostOperationFailure) {
            return Center(
                child: Text(state.error,
                    style: const TextStyle(color: Colors.red)));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
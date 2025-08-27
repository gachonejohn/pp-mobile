import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_event.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';
import 'package:petropal/features/post/presentation/pages/post_detail_page.dart';
import 'package:petropal/core/constants/app_colors.dart';
import 'package:petropal/core/constants/app_text_styles.dart';

// ... imports remain unchanged ...

class MyProfilePostsTab extends StatefulWidget {
  const MyProfilePostsTab({super.key});

  @override
  State<MyProfilePostsTab> createState() => _MyProfilePostsTabState();
}

class _MyProfilePostsTabState extends State<MyProfilePostsTab> {
  bool _dispatched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_dispatched) {
      context.read<PostBloc>().add(const FetchMyPosts());
      _dispatched = true;
    }
  }

  String _getPostedAgo(DateTime createdAt) {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    if (diff.inDays >= 7) {
      final weeks = (diff.inDays / 7).floor();
      return 'Posted ${weeks}week${weeks > 1 ? 's' : ''} ago';
    } else if (diff.inDays >= 1) {
      return 'Posted ${diff.inDays}d ago';
    } else if (diff.inHours >= 1) {
      return 'Posted ${diff.inHours}h ago';
    } else if (diff.inMinutes >= 1) {
      return 'Posted ${diff.inMinutes}min ago';
    }
    return 'Posted now';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 380,
      margin: const EdgeInsets.only(left: 20, top: 16),
      child: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state is PostLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PostListLoaded) {
            final posts = state.posts;
            if (posts.isEmpty) {
              return Center(
                child: Text(
                  "No posts yet.",
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.textSecondary),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, idx) {
                final post = posts[idx];
                final imageUrl = (post.images.isNotEmpty)
                    ? post.images.first.imageUrl
                    : null;

                return GestureDetector(
                  onTap: () {
                    context.push('/posts/${post.postId}');
                  },
                  child: Container(
                    width: 380,
                    constraints: const BoxConstraints(
                      minHeight: 136.79,
                      // Remove maxHeight so description can wrap to two lines without overflow
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rectangle image with border radius 8px
                        Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageUrl != null
                                ? Image.network(
                                    imageUrl,
                                    width: 130,
                                    height: 136.7899932861328,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 130,
                                    height: 136.7899932861328,
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.image,
                                        size: 40, color: Colors.white),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Content (no fixed height!)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize:
                                  MainAxisSize.min, // allow to shrink if needed
                              children: [
                                // Title row (NO badge)
                                Text(
                                  post.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15,
                                    height: 18.48 / 15,
                                    letterSpacing: -0.17,
                                    color: Color(0xFF383838),
                                  ),
                                ),
                                // Description (2 lines, ellipsis)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 2, bottom: 2),
                                  child: Text(
                                    (post.description ?? '').trim(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      color: Color(0xFF383838),
                                    ),
                                  ),
                                ),
                                // Category
                                Text(
                                  post.category.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Color(0xFF383838),
                                  ),
                                ),
                                // Price (with bigger gap after)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 8, bottom: 8),
                                  child: Text(
                                    post.price != null && post.price!.isNotEmpty
                                        ? 'KES ${post.price}'
                                        : '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                      fontSize: 14,
                                      color: Color(0xFF121212),
                                    ),
                                  ),
                                ),
                                // Location (move below price, bigger gap above)
                                Row(
                                  children: [
                                    const Icon(Icons.location_on,
                                        size: 16, color: Color(0xFF012F6B)),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        post.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w400,
                                          fontSize: 14,
                                          color: Color(0xFF121212),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                // Time since posted
                                const SizedBox(height: 6),
                                Text(
                                  _getPostedAgo(post.createdAt),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                    color: Color(0xFF828282),
                                  ),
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
          if (state is PostOperationFailure) {
            return Center(
              child: Text(state.error,
                  style: const TextStyle(color: AppColors.error)),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

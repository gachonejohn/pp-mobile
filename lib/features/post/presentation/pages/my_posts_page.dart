import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/home/presentation/pages/home_page.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_event.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';
import 'package:petropal/features/post/presentation/pages/edit_post_page.dart';
import 'package:petropal/features/post/presentation/pages/post_image_manager_page.dart';
import 'package:petropal/features/post/presentation/pages/post_detail_page.dart';
import 'package:petropal/core/constants/app_colors.dart';
import 'package:petropal/core/constants/app_text_styles.dart';

import 'package:petropal/features/home/presentation/widgets/custom_bottom_nav.dart';

// RouteObserver for navigation awareness
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class MyPostsPage extends StatefulWidget {
  const MyPostsPage({super.key});

  @override
  State<MyPostsPage> createState() => _MyPostsPageState();
}

class _MyPostsPageState extends State<MyPostsPage> with RouteAware {
  @override
  void initState() {
    super.initState();
    // Always fetch posts when page is (re)created, e.g. after popping navigation stack
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostBloc>().add(const FetchMyPosts());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to RouteObserver to listen for navigation events
    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // This is called when coming back to this page via back navigation (pop)
  @override
  void didPopNext() {
    // Refetch my posts every time page becomes visible again
    context.read<PostBloc>().add(const FetchMyPosts());
    super.didPopNext();
  }

  // Helper for time display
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

  // Helper for handling navigation from create/edit and ensuring refresh
  Future<void> _openEditOrCreate({dynamic post}) async {
    // Wait for result from EditPostPage (or creation) using GoRouter
    final result =
        await context.push<bool>('/posts/edit', extra: {'post': post});
    // If a post was created/edited (you can standardize this with bool or string on success)
    if (result == true) {
      // Refetch posts so the new/edited post is shown
      context.read<PostBloc>().add(const FetchMyPosts());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundSecondary,
      appBar: AppBar(
        elevation: 1,
        backgroundColor: AppColors.backgroundPrimary,
        title: Text('My Posts',
            style: AppTextStyles.h5.copyWith(color: AppColors.primary500)),
        iconTheme: const IconThemeData(color: AppColors.primary500),
      ),
      body: BlocBuilder<PostBloc, PostState>(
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
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
              itemCount: posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, idx) {
                final post = posts[idx];
                final imageUrl = (post.images.isNotEmpty)
                    ? post.images.first.imageUrl
                    : null;

                return Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.backgroundCard,
                  child: Container(
                    width: 380,
                    constraints: const BoxConstraints(
                      minHeight: 136.79,
                      maxHeight: 200,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 4),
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
                        // Content
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8.0, horizontal: 0),
                            child: Stack(
                              children: [
                                // Main content
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Title & Badge Row
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Text(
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
                                        ),
                                        // Verification badge with margin
                                        Container(
                                          margin: const EdgeInsets.only(
                                              left: 8, right: 40),
                                          width: 20,
                                          height: 20,
                                          alignment: Alignment.center,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF012F6B),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.check,
                                              color: Colors.white, size: 16),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    // Company Name (with ellipsis if long)
                                    Text(
                                      post.userName ?? "",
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
                                    const SizedBox(height: 6),
                                    // Location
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
                                    // Price (with ellipsis if long)
                                    Text(
                                      post.price != null &&
                                              post.price!.isNotEmpty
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
                                    const SizedBox(height: 6),
                                    // Time since posted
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
                                // PopupMenuButton (menu icon) at the top right
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: PopupMenuButton<String>(
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    icon: const Icon(Icons.more_vert, size: 22),
                                    onSelected: (value) async {
                                      if (value == 'edit') {
                                        await _openEditOrCreate(post: post);
                                      } else if (value == 'images') {
                                        await context
                                            .push('/posts/images', extra: {
                                          'postId': post.postId,
                                          'currentImages': post.images,
                                        });
                                        // Refetch after image manage, in case of changes
                                        context
                                            .read<PostBloc>()
                                            .add(const FetchMyPosts());
                                      } else if (value == 'detail') {
                                        await context
                                            .push('/posts/${post.postId}');
                                        // Optionally, refetch here as well
                                        context
                                            .read<PostBloc>()
                                            .add(const FetchMyPosts());
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                          value: 'edit', child: Text('Edit')),
                                      const PopupMenuItem(
                                          value: 'images',
                                          child: Text('Manage Images')),
                                      const PopupMenuItem(
                                          value: 'detail',
                                          child: Text('View Details')),
                                    ],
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.secondary500,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Create Post',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        onPressed: () async {
          await _openEditOrCreate();
        },
      ),
      bottomNavigationBar: CustomBottomNav(
          currentIndex: 2, // Posts tab index
          onTap: (index) {
            if (index == 0) {
              context.go('/');
            }
            // ... handle other indexes
          }),
    );
  }
}

/*
EXPLANATION OF THE KEY FIXES:
- The page always fetches posts in initState and when it becomes visible again (didPopNext), ensuring the list is up-to-date after any navigation or post creation/edit.
- When you create or edit a post, you await the result; if successful (result == true), you dispatch FetchMyPosts to reload the list.
- When managing images or viewing detail, you also refetch after returning.
- Uses RouteObserver for navigation events. Make sure routeObserver is registered in your MaterialApp's navigatorObservers.

To make sure create/edit returns 'true' on success, return true from EditPostPage/creation flow after a successful post (Navigator.pop(context, true);).
*/

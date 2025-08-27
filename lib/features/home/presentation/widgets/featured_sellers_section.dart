import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/discover/presentation/bloc/discover_bloc.dart';
import 'package:petropal/features/discover/presentation/bloc/discover_event.dart';
import 'package:petropal/features/discover/presentation/bloc/discover_state.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

// Import PostBloc/PostState and Post model
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';
import 'package:petropal/features/post/domain/entities/post.dart';

class FeaturedSellersSection extends StatefulWidget {
  const FeaturedSellersSection({super.key});

  @override
  State<FeaturedSellersSection> createState() => _FeaturedSellersSectionState();
}

class _FeaturedSellersSectionState extends State<FeaturedSellersSection> {
  @override
  void initState() {
    super.initState();
    // Fetch featured users on widget build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DiscoverBloc>().add(GetFeaturedUsersEvent());
    });
  }

  /// Checks if the user has any post (from [sellerPosts])
  /// that is less than 24 hours old.
  bool hasRecentPost(List<Post> sellerPosts, String sellerId) {
    final now = DateTime.now();
    for (final post in sellerPosts) {
      final diff = now.difference(post.createdAt);
      if (diff.inHours < 24) {
        // LOG: Found a recent post for this seller
        // ignore: avoid_print
        print('[FeaturedSellersSection] Seller $sellerId has recent post: ${post.postId} at ${post.createdAt}');
        return true;
      }
    }
    // LOG: No recent post for this seller
    // ignore: avoid_print
    print('[FeaturedSellersSection] Seller $sellerId has NO post within 24 hours.');
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Featured Dealers',
              style: AppTextStyles.h5,
            ),
            TextButton(
              onPressed: () {
                // Navigate to Discover page using GoRouter
                context.go('/discover');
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
        // NESTED BlocBuilder for both DiscoverBloc and PostBloc!
        BlocBuilder<DiscoverBloc, DiscoverState>(
          builder: (context, discoverState) {
            if (discoverState is DiscoverLoading || discoverState is DiscoverInitial) {
              // Show loading placeholders
              return SizedBox(
                height: 100,
                child: Row(
                  children: List.generate(4, (index) {
                    return Container(
                      width: 80,
                      margin: const EdgeInsets.only(right: 16),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 50,
                            height: 10,
                            color: Colors.grey[200],
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              );
            }
            if (discoverState is FeaturedUsersLoaded) {
              final sellers = discoverState.featuredUsers;

              // NEST: Get the posts list from PostBloc!
              return BlocBuilder<PostBloc, PostState>(
                builder: (context, postState) {
                  List<Post> posts = [];
                  if (postState is PostListLoaded) {
                    posts = postState.posts;
                  }
                  // LOG: Print the number of posts and sellers for debug
                  // ignore: avoid_print
                  print('[FeaturedSellersSection] Loaded ${sellers.length} sellers and ${posts.length} posts.');

                  return SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: sellers.length,
                      itemBuilder: (context, index) {
                        final seller = sellers[index];
                        final profile = seller.profile;
                        final sellerName = profile?.companyName ?? seller.fullName;
                        final profilePicture = profile?.profilePicture;
                        final sellerId = seller.accId;

                        // Find all posts by this seller
                        final sellerPosts = posts
                            .where((post) => post.userId == sellerId)
                            .toList();

                        // Check if they have any post <24h
                        final isRecent = hasRecentPost(sellerPosts, sellerId);

                        // Determine ring color
                        Color ringColor = isRecent
                            ? const Color(0xFFFF8C00)   // orange ring if any recent
                            : const Color(0xFFb0b0b0);  // gray otherwise

                        ImageProvider? imageProvider;
                        if (profilePicture != null && profilePicture.isNotEmpty) {
                          if (profilePicture.startsWith('http')) {
                            imageProvider = NetworkImage(profilePicture);
                          } else if (profilePicture.startsWith('/media/')) {
                            imageProvider = NetworkImage(
                                'http://127.0.0.1:8000$profilePicture');
                          } else {
                            imageProvider = AssetImage(profilePicture);
                          }
                        } else {
                          imageProvider =
                              const AssetImage('images/default_profile.jpg');
                        }

                        return GestureDetector(
                          onTap: () {
                            // FIX: Use push instead of go, and pass Account as extra
                            context.push(
                              '/profile/$sellerId',
                              extra: seller, // Pass the Account object for consistency
                            );
                          },
                          child: Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 16),
                            child: Column(
                              children: [
                                Container(
                                  width: 62,
                                  height: 62,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: ringColor,
                                      width: 3.0,
                                    ),
                                  ),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      image: DecorationImage(
                                        image: imageProvider,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  sellerName,
                                  style: AppTextStyles.captionBold,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            }
            if (discoverState is DiscoverError) {
              // Error state for loading featured sellers
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Center(
                  child: Text(
                    'Could not load featured sellers',
                    style: TextStyle(color: Colors.red[400], fontSize: 13),
                  ),
                ),
              );
            }
            // No data fallback
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

}
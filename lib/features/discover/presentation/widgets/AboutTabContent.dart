import 'package:go_router/go_router.dart';
// lib/features/discover/presentation/widgets/about_tab_content.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../profile/domain/entities/account.dart';
import 'package:petropal/features/post/domain/entities/post.dart';
import 'package:petropal/features/post/presentation/pages/post_detail_page.dart';

class AboutTabContent extends StatelessWidget {
  final Account account;
  final Post? recentPost;
  final VoidCallback? onSeeAllPosts;

  const AboutTabContent({
    super.key,
    required this.account,
    this.recentPost,
    this.onSeeAllPosts,
  });

  @override
  Widget build(BuildContext context) {
    final profile = account.profile;
    final aboutBio = profile?.aboutBio ?? 'No description available.';
    final services = profile?.interests ?? [];

    return Container(
      width: 380,
      constraints: const BoxConstraints(minHeight: 434),
      margin: const EdgeInsets.only(left: 20, top: 16),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // About Section
            const Text(
              'About',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                fontSize: 15,
                height: 1.232,
                letterSpacing: -0.15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              aboutBio,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
                fontSize: 12,
                height: 1.54,
                letterSpacing: -0.12,
              ),
            ),
            const SizedBox(height: 16),

            // Services Provided
            if (services.isNotEmpty) ...[
              const Text(
                'Services Provided',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  height: 1.232,
                  letterSpacing: -0.15,
                ),
              ),
              const SizedBox(height: 8),
              ...services.map((service) => _buildServiceItem('• $service')),
              const SizedBox(height: 24),
            ],

            // Recent Posts Section (styled as design)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Posts',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    fontFamily: 'Inter',
                  ),
                ),
                GestureDetector(
                  onTap: onSeeAllPosts,
                  child: const Row(
                    children: [
                      Text(
                        "See all",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 15,
                          color: Color(0xFF012F6B),
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(Icons.chevron_right,
                          size: 18, color: Color(0xFF012F6B)),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 14),
            if (recentPost != null) _RecentPostFeedCard(post: recentPost!),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w400,
          fontSize: 12,
          height: 1.54,
          letterSpacing: -0.12,
        ),
      ),
    );
  }
}

class _RecentPostFeedCard extends StatelessWidget {
  final Post post;
  const _RecentPostFeedCard({Key? key, required this.post}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String postedTime = _getRelativeTime(post.createdAt);
    final String? userName = (post.userName is String &&
            post.userName != null &&
            (post.userName as String).trim().isNotEmpty)
        ? post.userName as String
        : null;

    return GestureDetector(
      onTap: () {
        // Use GoRouter to navigate to the post detail page, passing postId as a path parameter
        context.push('/posts/${post.postId}');
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                post.images.isNotEmpty
                    ? post.images.first.imageUrl
                    : 'https://via.placeholder.com/130x137.png?text=No+Image',
                width: 130,
                height: 136.7899932861328,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            // Card Content
            Expanded(
              child: Container(
                // Remove fixed height to avoid overflow
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      post.title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                        letterSpacing: -0.17,
                        color: Color(0xFF383838),
                      ),
                    ),
                    // Description (always show, 2 lines ellipsis)
                    Padding(
                      padding: const EdgeInsets.only(top: 3, bottom: 3),
                      child: Text(
                        (post.description ?? '').trim().isNotEmpty
                            ? post.description!
                            : "No description",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 13,
                          color: Color(0xFF383838),
                        ),
                      ),
                    ),
                    // Show company name ONLY if present
                    if (userName != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                userName,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15,
                                  color: Color(0xFF383838),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Location
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: 16, color: Color(0xFF012F6B)),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            post.location,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              fontSize: 14,
                              color: Color(0xFF383838),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Price
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        post.price != null && post.price!.isNotEmpty
                            ? 'KES ${post.price}'
                            : '',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: Color(0xFF383838),
                        ),
                      ),
                    ),
                    // Posted time
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "Posted $postedTime",
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w400,
                          fontSize: 14,
                          color: Color(0xFF828282),
                        ),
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
  }

  static String _getRelativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays >= 7) {
      final weeks = (diff.inDays / 7).floor();
      return "$weeks week${weeks > 1 ? 's' : ''} ago";
    }
    if (diff.inDays >= 1) {
      return "${diff.inDays}d ago";
    }
    if (diff.inHours >= 1) {
      return "${diff.inHours}h ago";
    }
    if (diff.inMinutes >= 1) {
      return "${diff.inMinutes}min ago";
    }
    return "now";
  }
}

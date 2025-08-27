import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/core/di/injection_container.dart' as di;
import 'package:petropal/features/post/domain/entities/post.dart';
import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';
import 'package:petropal/features/profile/presentation/bloc/profile_bloc.dart';


import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class LatestListingsSection extends StatelessWidget {
  const LatestListingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostBloc, PostState>(
      builder: (context, state) {
        List<Post> listings = [];

        if (state is PostListLoaded) {
          listings = List<Post>.from(state.posts);
        } else if (state is PostDetailLoaded) {
          final newPost = state.post;
          final postBloc = BlocProvider.of<PostBloc>(context);
          final previousState = postBloc.state;
          if (previousState is PostListLoaded) {
            listings = [newPost, ...previousState.posts.where((p) => p.postId != newPost.postId)];
          } else {
            listings = [newPost];
          }
        }

        if (listings.length > 7) {
          listings = listings.sublist(0, 7);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Latest Listings',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0C0C0C),
                      fontFamily: 'Inter',
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context.push('/feed');
                    },
                    child: const Text(
                      'See all >',
                      style: TextStyle(
                        color: Color(0xFF012F6B),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (listings.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'No listings available.',
                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.grey),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                itemCount: listings.length > 5 ? 5 : listings.length,
                itemBuilder: (context, index) {
                  final post = listings[index];
                  final primaryImage = post.images.isNotEmpty
                      ? post.images.firstWhere(
                          (img) => img.isPrimary == true,
                          orElse: () => post.images.first)
                      : null;

                  return BlocProvider<ProfileBloc>.value(
                    value: di.sl<ProfileBloc>(),
                    child: _PostWithProfile(
                      post: post,
                      primaryImage: primaryImage,
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _PostWithProfile extends StatefulWidget {
  final Post post;
  final PostImage? primaryImage;

  const _PostWithProfile({
    super.key,
    required this.post,
    required this.primaryImage,
  });

  @override
  State<_PostWithProfile> createState() => _PostWithProfileState();
}

class _PostWithProfileState extends State<_PostWithProfile> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(GetProfileEvent(accId: widget.post.userId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        String companyOrFullName = '';
        bool isVerified = false;

        if (profileState is ProfileLoaded) {
          final profile = profileState.account.profile;
          companyOrFullName = profile?.companyName ?? profileState.account.fullName ?? '';
          if (companyOrFullName.length > 30) {
            companyOrFullName = companyOrFullName.substring(0, 30) + '...';
          }
          isVerified = profileState.account.isVerified;
        }

        return GestureDetector(
          onTap: () {
           context.push('/posts/${widget.post.postId}');
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    image: widget.primaryImage != null
                        ? DecorationImage(
                            image: NetworkImage(widget.primaryImage!.imageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: AppColors.backgroundSecondary,
                  ),
                  child: widget.primaryImage == null
                      ? const Icon(Icons.image, size: 40, color: Colors.grey)
                      : null,
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // FIRST LINE: Company/Full Name with badge
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              companyOrFullName.isNotEmpty
                                  ? companyOrFullName
                                  : 'Loading...',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF121212),
                                fontFamily: 'Inter',
                                height: 1.3196,
                                letterSpacing: -0.14,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isVerified) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 19,
                              height: 19,
                              decoration: BoxDecoration(
                                color: const Color(0xFF012F6B),
                                borderRadius: BorderRadius.circular(9.5),
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 12,
                                weight: 800,
                              ),
                            ),
                          ]
                        ],
                      ),
                      const SizedBox(height: 4),
                      // SECOND LINE: Post title
                      Text(
                        widget.post.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF383838),
                          fontFamily: 'Inter',
                          height: 1.2317,
                          letterSpacing: -0.174,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          SvgPicture.string(
                            '''<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 18 18" fill="none">
                              <path d="M9.41984 15.615C9.29743 15.7029 9.15053 15.7502 8.99984 15.7502C8.84914 15.7502 8.70224 15.7029 8.57983 15.615C4.95809 13.0335 1.11434 7.7235 5.00009 3.8865C6.06684 2.83714 7.50346 2.24934 8.99984 2.25C10.4998 2.25 11.9391 2.83875 12.9996 3.88575C16.8853 7.72275 13.0416 13.032 9.41984 15.615Z" stroke="#012F6B" stroke-width="1.125" stroke-linecap="round" stroke-linejoin="round"/>
                              <path d="M8.99959 9C9.39741 9 9.77894 8.84196 10.0602 8.56066C10.3416 8.27936 10.4996 7.89782 10.4996 7.5C10.4996 7.10218 10.3416 6.72064 10.0602 6.43934C9.77894 6.15804 9.39741 6 8.99959 6C8.60176 6 8.22023 6.15804 7.93893 6.43934C7.65762 6.72064 7.49959 7.10218 7.49959 7.5C7.49959 7.89782 7.65762 8.27936 7.93893 8.56066C8.22023 8.84196 8.60176 9 8.99959 9Z" stroke="#012F6B" stroke-width="1.125" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>''',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.post.location,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF121212),
                                fontFamily: 'Inter',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.post.price != null && widget.post.price!.isNotEmpty
                            ? 'KES ${widget.post.price}'
                            : '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF121212),
                          fontFamily: 'Inter',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Posted ${_postedAgo(widget.post.createdAt)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF828282),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _postedAgo(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
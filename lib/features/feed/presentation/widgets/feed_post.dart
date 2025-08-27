import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/core/di/injection_container.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_event.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_state.dart';
import 'package:petropal/features/post/domain/entities/post.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import 'package:petropal/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:petropal/features/profile/presentation/bloc/rating_bloc.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_event.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_state.dart';
import 'dart:async';
// AuthBloc import for checking logged-in user
import 'package:petropal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:petropal/features/post/presentation/widgets/share_widget.dart';

class FeedPost extends StatelessWidget {
  final Post post;

  const FeedPost({super.key, required this.post});

  void _showShareDialog(BuildContext parentContext, String postId) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: BlocProvider.of<PostInteractionBloc>(parentContext),
          child: ShareWidget(postId: postId, parentContext: parentContext),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get the logged-in user id from AuthBloc
    final authState = context.read<AuthBloc>().state;
    String? loggedInUserId;
    if (authState is AuthAuthenticated) {
      loggedInUserId = authState.user.accId;
    }

    final isOwnPost = loggedInUserId != null && post.userId == loggedInUserId;

    return MultiBlocProvider(
      providers: [
        BlocProvider<PostInteractionBloc>(
          create: (context) =>
              sl<PostInteractionBloc>()..add(FetchPostStatsEvent(post.postId)),
        ),
        BlocProvider<ProfileBloc>(
          create: (context) =>
              sl<ProfileBloc>()..add(GetProfileEvent(accId: post.userId)),
        ),
        BlocProvider<RatingBloc>(
          create: (context) =>
              sl<RatingBloc>()..add(GetRatingsEvent(accId: post.userId)),
        ),
        BlocProvider<MessengerBloc>(
          create: (context) => sl<MessengerBloc>(), // MessengerBloc instance
        ),
      ],
      child: Builder(
        builder: (context) => GestureDetector(
          onTap: () {
            context.push('/posts/${post.postId}');
          },
          child: Container(
            width: 360,
            margin:
                const EdgeInsets.only(bottom: 16, left: 8, right: 8, top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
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
                // Post Header with Profile Image and Rating
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      BlocBuilder<ProfileBloc, ProfileState>(
                        builder: (context, profileState) {
                          String? profileImage;
                          String? companyName;
                          if (profileState is ProfileLoaded) {
                            profileImage =
                                profileState.account.profile?.profilePicture;
                            companyName =
                                profileState.account.profile?.companyName;
                          }
                          return Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: profileImage != null &&
                                      profileImage.isNotEmpty
                                  ? DecorationImage(
                                      image: profileImage.startsWith('http')
                                          ? NetworkImage(profileImage)
                                          : AssetImage(profileImage)
                                              as ImageProvider,
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                              color: AppColors.backgroundSecondary,
                            ),
                            child:
                                (profileImage == null || profileImage.isEmpty)
                                    ? const Icon(Icons.person,
                                        size: 30, color: Colors.grey)
                                    : null,
                          );
                        },
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: BlocBuilder<ProfileBloc, ProfileState>(
                                    builder: (context, profileState) {
                                      String? companyName;
                                      String? fullName;
                                      if (profileState is ProfileLoaded) {
                                        companyName = profileState.account.profile?.companyName;
                                        fullName = profileState.account.fullName;
                                      }
                                      final displayName = (companyName != null && companyName.isNotEmpty)
                                          ? companyName
                                          : (fullName != null && fullName.isNotEmpty)
                                              ? fullName
                                              : (post.title != null && post.title.isNotEmpty)
                                                  ? post.title
                                                  : post.category.name;
                                      return Text(
                                        displayName,
                                        style: AppTextStyles.h6,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.check_circle,
                                    color: Color(0xFF012F6B), size: 18),
                              ],
                            ),
                            const SizedBox(height: 4),
                            BlocBuilder<RatingBloc, RatingState>(
                              builder: (context, ratingState) {
                                double avgRating = 0.0;
                                if (ratingState is RatingsLoaded) {
                                  avgRating = ratingState.averageRating;
                                }
                                List<Widget> stars = [];
                                int fullStars = avgRating.floor();
                                bool hasHalfStar = (avgRating - fullStars) >= 0.25 && (avgRating - fullStars) < 0.75;
                                int starCount = 5;
                                for (int i = 0; i < starCount; i++) {
                                  if (i < fullStars) {
                                    stars.add(const Icon(Icons.star,
                                        color: Colors.amber, size: 16));
                                  } else if (i == fullStars && hasHalfStar) {
                                    stars.add(const Icon(Icons.star_half,
                                        color: Colors.amber, size: 16));
                                  } else {
                                    stars.add(const Icon(Icons.star_border,
                                        color: Colors.amber, size: 16));
                                  }
                                }
                                return Row(
                                  children: [
                                    ...stars,
                                    const SizedBox(width: 4),
                                    Text(
                                      avgRating > 0
                                          ? avgRating.toStringAsFixed(1)
                                          : '0.0',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // --- Post Title (always above description) ---
                if (post.title != null && post.title.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Text(
                      post.title,
                      style: AppTextStyles.h6,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                // --- DESCRIPTION CARD: Custom as per settings, logs included ---
                Builder(
                  builder: (context) {
                    final String descriptionText = post.description;
                    return Container(
                      width: 344,
                      height: 37,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 0),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        descriptionText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: 14,
                          height: 18.48 / 14,
                          letterSpacing: -0.01,
                          backgroundColor: Color(0x006C7278),
                          color: Color(0xFF6C7278),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                if (post.images.isNotEmpty)
                  Container(
                    width: double.infinity,
                    height: 200,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(post.images.first.imageUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location
                      Text(
                        post.location,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.normal,
                          fontSize: 16,
                          height: 18.48 / 16,
                          letterSpacing: -0.01,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Price (only if not null and not empty)
                      if (post.price != null && post.price.toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0, bottom: 2.0),
                          child: Text(
                            post.price.toString(),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              fontStyle: FontStyle.normal,
                              fontSize: 15,
                              height: 1.25,
                              color: Color(0xFF012F6B),
                              letterSpacing: 0,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 17,
                            color: Color(0xFF828282),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _postedAgo(post.createdAt),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.normal,
                              fontSize: 14,
                              height: 1.0,
                              letterSpacing: 0,
                              color: Color(0xFF828282),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: BlocBuilder<PostInteractionBloc, PostInteractionState>(
                    builder: (context, interactionState) {
                      bool isLiked = false;
                      int likes = 0;
                      if (interactionState is PostStatsLoaded) {
                        isLiked = interactionState.stats.isLiked;
                        likes = interactionState.stats.likesCount;
                      }
                      if (interactionState is PostLikeUpdated) {
                        isLiked = interactionState.isLiked;
                        context
                            .read<PostInteractionBloc>()
                            .add(FetchPostStatsEvent(post.postId));
                      }
                      return Row(
                        children: [
                          IconButton(
                            icon: SvgPicture.asset(
                              'assets/icons/Like button.svg',
                              width: 24,
                              height: 24,
                              colorFilter: isLiked
                                  ? const ColorFilter.mode(
                                      Colors.red, BlendMode.srcIn)
                                  : null,
                            ),
                            onPressed: () {
                              context
                                  .read<PostInteractionBloc>()
                                  .add(TogglePostLikeEvent(post.postId));
                            },
                          ),
                          Text('$likes'),
                          const SizedBox(width: 18),
                          IconButton(
                            icon: SvgPicture.asset(
                              'assets/icons/Comment button.svg',
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () {
                              context.push('/posts/${post.postId}');
                            },
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: SvgPicture.asset(
                              'assets/icons/Share button.svg',
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () {
                              _showShareDialog(context, post.postId);
                            },
                          ),
                          const Spacer(),
                          // --- Start Chat Button (hide or disable if own post) ---
                          SizedBox(
                            width: 73,
                            height: 26,
                            child: Builder(
                              builder: (context) {
                                return ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isOwnPost
                                        ? Colors.grey[400]
                                        : const Color(0xFFFF8C00),
                                    minimumSize: const Size(73, 26),
                                    maximumSize: const Size(73, 26),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 5.91,
                                    ),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(7.09),
                                      side: const BorderSide(
                                        color: Colors.transparent,
                                        width: 0.6,
                                      ),
                                    ),
                                  ),
                                  onPressed: isOwnPost
                                      ? null
                                      : () async {
                                          // Show loading dialog
                                          showDialog(
                                            context: context,
                                            barrierDismissible: false,
                                            builder: (_) => const Center(child: CircularProgressIndicator()),
                                          );
                                          final messengerBloc = context.read<MessengerBloc>();
                                          final accId = post.userId;
                                          final profileBloc = context.read<ProfileBloc>();
                                          late StreamSubscription sub;
                                          sub = messengerBloc.stream.listen((state) {
                                            if (state is ConversationLoaded) {
                                              Navigator.of(context, rootNavigator: true).pop(); // dismiss dialog
                                              sub.cancel();
                                              // Get profile for companyName/logo
                                              String? companyName;
                                              String? profilePicture;
                                              bool isVerified = false;
                                              final profileState = profileBloc.state;
                                              if (profileState is ProfileLoaded) {
                                                companyName = profileState.account.profile?.companyName ?? profileState.account.fullName;
                                                profilePicture = profileState.account.profile?.profilePicture ?? '';
                                                isVerified = profileState.account.isVerified;
                                              }
                                              // Navigate to IndividualChatPage
                                              context.push('/messages/chat', extra: {
                                                'conversation': state.conversation,
                                                'companyName': companyName ?? post.title,
                                                'companyLogo': profilePicture ?? '',
                                                'isVerified': isVerified,
                                                'activeStatus': 'Active now',
                                              });
                                            } else if (state is MessengerError) {
                                              Navigator.of(context, rootNavigator: true).pop();
                                              sub.cancel();
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text('Could not start chat: ${state.error}')),
                                              );
                                            }
                                          });
                                          messengerBloc.add(LoadConversationWithUser(accId));
                                        },
                                  child: const Text(
                                    'Start Chat',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w600,
                                      fontSize: 9.45,
                                      height: 14.18 / 9.45,
                                      color: Colors.white,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _postedAgo(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

}
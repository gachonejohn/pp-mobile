// lib/features/discover/presentation/pages/profile_visit_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/core/di/injection_container.dart' as di;
import 'package:petropal/features/discover/presentation/widgets/AboutTabContent.dart';
import 'package:petropal/features/discover/presentation/widgets/CompanyDetailsSection.dart';
import 'package:petropal/features/discover/presentation/widgets/ProfileHeaderSection.dart';
import 'package:petropal/features/discover/presentation/widgets/ProfileTabNavigation.dart';
import 'package:petropal/features/discover/presentation/widgets/StartChatButton.dart';
import '../../../profile/domain/entities/account.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/follow_bloc.dart';
import '../../../profile/presentation/bloc/rating_bloc.dart';
import '../../../profile/domain/entities/rating.dart';
import '../../../profile/presentation/widgets/reviews_tab_content.dart';
import '../../../feed/presentation/widgets/feed_post.dart';
// NEW: MessengerBloc import
import '../../../messages/presentation/bloc/messenger_bloc.dart';
import '../../../messages/presentation/bloc/messenger_event.dart';
import '../../../messages/presentation/bloc/messenger_state.dart';

import 'package:petropal/features/post/presentation/bloc/post_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/post_event.dart';
import 'package:petropal/features/post/presentation/bloc/post_state.dart';
import 'package:petropal/features/post/domain/entities/post.dart';

class ProfileVisitPage extends StatefulWidget {
  final Account? account; // <-- Made nullable
  final String accId;     // <-- Add accId param

  const ProfileVisitPage({
    super.key,
    required this.accId,
    this.account,
  });

  @override
  State<ProfileVisitPage> createState() => _ProfileVisitPageState();
}

class _ProfileVisitPageState extends State<ProfileVisitPage> {
  int _selectedTabIndex = 0;
  bool _isFollowing = false;
  bool _isCheckingFollowStatus = true;
  bool _isPerformingAction = false;
  String? _lastMessage;
  late FollowBloc _followBloc;
  late RatingBloc _ratingBloc;

  int? _localFollowersCount;
  List<Rating>? _localRatings;
  double? _localAverageRating;
  Map<int, int>? _localRatingDistribution;
  int? _localRatingsCount;

  @override
  void initState() {
    super.initState();
    _localFollowersCount = widget.account?.followersCount;
    _localRatingsCount = widget.account?.ratingsCount;
    _localAverageRating = widget.account?.averageRating;

    _followBloc = di.sl<FollowBloc>();
    _followBloc.stream.listen(_handleFollowStateChange);

    _ratingBloc = di.sl<RatingBloc>();
    _ratingBloc.stream.listen(_handleRatingStateChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Fetch account by accId if not provided
      if (widget.account == null && widget.accId.isNotEmpty) {
        context.read<ProfileBloc>().add(GetProfileEvent(accId: widget.accId));
      }
      _followBloc.add(CheckFollowStatusEvent(accId: widget.account?.accId ?? widget.accId));
      _ratingBloc.add(GetRatingsEvent(accId: widget.account?.accId ?? widget.accId));
    });
  }

  @override
  void dispose() {
    _followBloc.close();
    _ratingBloc.close();
    super.dispose();
  }

  void _handleFollowStateChange(FollowState state) {
    if (!mounted) return;
    if (state is FollowStatusLoaded) {
      setState(() {
        _isFollowing = state.isFollowing;
        _isCheckingFollowStatus = false;
        _isPerformingAction = false;
      });
    } else if (state is FollowActionLoading) {
      setState(() {
        _isPerformingAction = true;
      });
    } else if (state is FollowActionSuccess) {
      setState(() {
        _isFollowing = state.isFollowing;
        _isPerformingAction = false;
        if (_localFollowersCount != null) {
          if (state.isFollowing) {
            _localFollowersCount = _localFollowersCount! + 1;
          } else {
            _localFollowersCount = _localFollowersCount! - 1;
          }
        }
      });
      _showMessage(state.message);
    } else if (state is FollowError) {
      setState(() {
        _isCheckingFollowStatus = false;
        _isPerformingAction = false;
      });
      _showMessage('Error: ${state.message}', isError: true);
    }
  }

  void _handleRatingStateChange(RatingState state) {
    if (!mounted) return;
    if (state is RatingsLoaded) {
      setState(() {
        _localRatings = List<Rating>.from(state.ratings);
        _localAverageRating = state.averageRating;
        _localRatingDistribution = Map<int, int>.from(state.ratingDistribution);
        _localRatingsCount = state.ratings.length;
      });
    } else if (state is RatingCreateSuccess) {
      _showMessage('Rating submitted successfully');
      context.read<ProfileBloc>().add(
            GetProfileStatsEvent(accId: widget.account?.accId ?? widget.accId),
          );
      _ratingBloc.add(GetRatingsEvent(accId: widget.account?.accId ?? widget.accId));
    } else if (state is RatingError) {
      _showMessage('Error: ${state.message}', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (_lastMessage != message) {
      _lastMessage = message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Add PostBloc provider only for post-related widgets
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => di.sl<ProfileBloc>()
            ..add(GetProfileEvent(accId: widget.account?.accId ?? widget.accId)),
        ),
        BlocProvider.value(value: _followBloc),
        BlocProvider.value(value: _ratingBloc),
        BlocProvider<PostBloc>(
          create: (context) => di.sl<PostBloc>()
            ..add(const FetchPosts()), // Fetch all posts; filter in Dart below
        ),
        // --------- FIX: Provide MessengerBloc for StartChatButton -----------
        BlocProvider<MessengerBloc>(
          create: (context) => di.sl<MessengerBloc>(),
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.white,
        body: BlocListener<RatingBloc, RatingState>(
          bloc: _ratingBloc,
          listener: (context, state) {},
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              Account? effectiveAccount = widget.account;
              if (state is ProfileLoaded) {
                effectiveAccount = state.account;
              }
              if (effectiveAccount == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is ProfileLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is ProfileError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error: ${state.message}',
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<ProfileBloc>().add(
                                GetProfileEvent(accId: widget.account?.accId ?? widget.accId),
                              );
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              return SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileHeaderSection(account: effectiveAccount),
                    CompanyDetailsSection(
                      account: effectiveAccount,
                      stats: (state is ProfileLoaded)
                          ? state.stats?.copyWith(
                              followersCount: _localFollowersCount ?? state.stats?.followersCount,
                              ratingsCount: _localRatingsCount ?? state.stats?.ratingsCount,
                              averageRating: _localAverageRating ?? state.stats?.averageRating,
                            )
                          : null,
                      isFollowing: _isFollowing,
                      isCheckingFollowStatus: _isCheckingFollowStatus || _isPerformingAction,
                      onFollowPressed: _handleFollowPressed,
                    ),
                    const SizedBox(height: 16),
                    // StartChatButton is now safely under a MessengerBloc provider!
                    StartChatButton(account: effectiveAccount),
                    const SizedBox(height: 20),
                    ProfileTabNavigation(
                      selectedTabIndex: _selectedTabIndex,
                      onTabSelected: (index) {
                        setState(() {
                          _selectedTabIndex = index;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    // About Tab With Recent Post
                    if (_selectedTabIndex == 0)
                      BlocBuilder<PostBloc, PostState>(
                        builder: (context, postState) {
                          List<Post> userPosts = [];
                          if (postState is PostListLoaded) {
                            userPosts = postState.posts.where((p) {
                              return p.userId == effectiveAccount!.accId;
                            }).toList();
                          }
                          return AboutTabContent(
                            account: effectiveAccount!,
                            recentPost: userPosts.isNotEmpty ? userPosts.first : null,
                            onSeeAllPosts: () {
                              setState(() {
                                _selectedTabIndex = 1; // Switch to Posts tab
                              });
                            },
                          );
                        },
                      ),
                    // Posts Tab
                    if (_selectedTabIndex == 1)
                      BlocBuilder<PostBloc, PostState>(
                        builder: (context, postState) {
                          List<Post> userPosts = [];
                          if (postState is PostListLoaded) {
                            userPosts = postState.posts.where((p) {
                              return p.userId == effectiveAccount!.accId;
                            }).toList();
                          }
                          return Container(
                            width: 380,
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            child: userPosts.isEmpty
                                ? const Center(
                                    child: Text('No posts yet',
                                        style: TextStyle(color: Colors.grey)))
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: userPosts.length,
                                    itemBuilder: (context, idx) =>
                                        FeedPost(post: userPosts[idx]),
                                  ),
                          );
                        },
                      ),
                    // Reviews Tab
                    if (_selectedTabIndex == 2) _buildReviewsTab(context),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _handleFollowPressed() {
    if (_isPerformingAction || _isCheckingFollowStatus) return;
    if (_isFollowing) {
      _followBloc.add(UnfollowUserEvent(accId: widget.account?.accId ?? widget.accId));
    } else {
      _followBloc.add(FollowUserEvent(accId: widget.account?.accId ?? widget.accId));
    }
  }

  Widget _buildReviewsTab(BuildContext context) {
    if (_localRatings == null) {
      return Container(
        width: 380,
        height: 434,
        margin: const EdgeInsets.only(left: 20, top: 16),
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        Container(
          width: 380,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ElevatedButton(
            onPressed: () => _showRatingDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF012F6B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Review'),
          ),
        ),
        const SizedBox(height: 16),
        if (_localRatings!.isNotEmpty)
          ReviewsTabContent(
            ratings: _localRatings!,
            averageRating: _localAverageRating ?? 0.0,
            ratingDistribution: _localRatingDistribution ?? {},
          )
        else
          Container(
            width: 380,
            height: 300,
            margin: const EdgeInsets.only(left: 20, top: 16),
            child: const Center(
              child: Text(
                'No reviews yet',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showRatingDialog(BuildContext context) {
    int selectedRating = 5;
    final TextEditingController reviewController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(
                  'Rate ${widget.account?.profile?.companyName ?? widget.account?.fullName ?? ""}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedRating = index + 1;
                          });
                        },
                        child: Icon(
                          Icons.star,
                          size: 32,
                          color: index < selectedRating
                              ? Colors.orange
                              : Colors.grey[300],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reviewController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Write your review (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                BlocBuilder<RatingBloc, RatingState>(
                  bloc: _ratingBloc,
                  builder: (context, state) {
                    return TextButton(
                      onPressed: state is RatingCreateLoading
                          ? null
                          : () {
                              _ratingBloc.add(
                                CreateRatingEvent(
                                  ratedUserId: widget.account?.accId ?? widget.accId,
                                  ratingCount: selectedRating,
                                  reviewContent:
                                      reviewController.text.isNotEmpty
                                          ? reviewController.text
                                          : null,
                                ),
                              );
                              Navigator.of(dialogContext).pop();
                            },
                      child: state is RatingCreateLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Submit'),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
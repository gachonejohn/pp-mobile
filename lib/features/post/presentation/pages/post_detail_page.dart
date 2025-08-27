import 'package:petropal/features/post/data/datasources/post_remote_datasource.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:petropal/core/di/injection_container.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_event.dart';
import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import 'package:petropal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:petropal/features/home/presentation/widgets/custom_bottom_nav.dart';
import 'post_detail_content.dart';
import 'package:petropal/features/post/presentation/widgets/share_widget.dart';

String? getCurrentUserId(BuildContext context) {
  final state = context.read<AuthBloc>().state;
  if (state is AuthAuthenticated) {
    return state.user.accId;
  }
  return null;
}

String? getCurrentUserEmail(BuildContext context) {
  final state = context.read<AuthBloc>().state;
  if (state is AuthAuthenticated) {
    return state.user.email;
  }
  return null;
}

class PostDetailPage extends StatefulWidget {
  final String postId;
  const PostDetailPage({super.key, required this.postId});

  @override
  State<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends State<PostDetailPage> {
  late TextEditingController commentController;
  Map<String, TextEditingController> replyControllers = {};
  final String currency = "KES";

  @override
  void initState() {
    super.initState();
    commentController = TextEditingController();
    // Fetch post detail when entering page
    // Only use the root-provided PostBloc, never create a new one
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PostBloc>().add(FetchPostDetail(widget.postId));
        _recordView(); // <-- ADD THIS LINE
      }
    });
  }

  @override
  void dispose() {
    commentController.dispose();
    replyControllers.forEach((k, v) => v.dispose());
    super.dispose();
  }

  Future<void> _onRefresh() async {
    if (!mounted) return;
    context.read<PostBloc>().add(FetchPostDetail(widget.postId));
    context.read<PostInteractionBloc>().add(FetchPostStatsEvent(widget.postId));
    context.read<PostInteractionBloc>().add(FetchPostLikesEvent(widget.postId));
    context
        .read<PostInteractionBloc>()
        .add(FetchPostCommentsEvent(widget.postId));
  }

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
    // Only provide PostInteractionBloc here, DO NOT provide ProfileBloc here!
    // Use the root-provided ProfileBloc everywhere.
    return BlocProvider<PostInteractionBloc>(
      create: (context) => sl<PostInteractionBloc>()
        ..add(FetchPostStatsEvent(widget.postId))
        ..add(FetchPostLikesEvent(widget.postId))
        ..add(FetchPostCommentsEvent(widget.postId)),
      child: Scaffold(
        appBar: null,
        body: Column(
          children: [
            // Custom back button at the top
            Padding(
              padding:
                  const EdgeInsets.only(top: 16.0, left: 16.0, bottom: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
            // Title and share button row
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Post Detail',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () => _showShareDialog(context, widget.postId),
                    tooltip: "Share post",
                  ),
                ],
              ),
            ),
            // Expanded content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: PostDetailContent(
                  postId: widget.postId,
                  commentController: commentController,
                  replyControllers: replyControllers,
                  currency: currency,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: CustomBottomNav(
          currentIndex: -1,
          onTap: (index) {
            if (index == 0) {
              context.go('/');
            }
            if (index == 3) {
              context.go('/feed');
            }
          },
        ),
      ),
    );
  }

  Future<void> _recordView() async {
    final postRemoteDataSource = sl<PostRemoteDataSource>();
    await postRemoteDataSource.recordPostView(widget.postId);
  }

}
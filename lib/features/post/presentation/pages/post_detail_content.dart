import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/profile/presentation/bloc/profile_bloc.dart';
import '../bloc/post_bloc.dart';
import '../bloc/post_state.dart';
import '../../domain/entities/post.dart';
import '../../domain/entities/post_comment.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_event.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_state.dart';

import 'post_detail_page.dart';

class PostDetailContent extends StatefulWidget {
  final String postId;
  final TextEditingController commentController;
  final Map<String, TextEditingController> replyControllers;
  final String currency;

  const PostDetailContent({
    super.key,
    required this.postId,
    required this.commentController,
    required this.replyControllers,
    required this.currency,
  });

  @override
  State<PostDetailContent> createState() => _PostDetailContentState();
}

class _PostDetailContentState extends State<PostDetailContent> {
  int selectedImageIdx = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostBloc, PostState>(
      builder: (context, state) {
        if (state is PostLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is PostDetailLoaded) {
          final post = state.post;
          final images = post.images;
          final primaryIdx = images.isNotEmpty
              ? images.indexWhere((img) => img.isPrimary == true)
              : -1;
          List<String> imageUrls = images.map((e) => e.imageUrl).toList();
          // Always show the primary image first if available
          if (primaryIdx > 0) {
            final primary = imageUrls.removeAt(primaryIdx);
            imageUrls.insert(0, primary);
          }

          final showImageUrl = (selectedImageIdx >= 0 && selectedImageIdx < imageUrls.length)
              ? imageUrls[selectedImageIdx]
              : (imageUrls.isNotEmpty ? imageUrls[0] : null);

          // Use the root-provided ProfileBloc, never create a new one here!
          return BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, profileState) {
              // On every post change, fire GetProfileEvent if needed
              if (profileState is! ProfileLoaded || profileState.account.accId != post.userId) {
                context.read<ProfileBloc>().add(GetProfileEvent(accId: post.userId));
              }

              String companyOrFullName = '';
              bool isVerified = false;

              if (profileState is ProfileLoaded && profileState.account.accId == post.userId) {
                final profile = profileState.account.profile;
                companyOrFullName = profile?.companyName ?? profileState.account.fullName ?? '';
                if (companyOrFullName.length > 30) {
                  companyOrFullName = companyOrFullName.substring(0, 30) + '...';
                }
                isVerified = profileState.account.isVerified;
              }

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Main large image
                      if (showImageUrl != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            showImageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                      // Small images horizontal scroll
                      if (imageUrls.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 10),
                          child: SizedBox(
                            height: 100,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: imageUrls.length,
                              itemBuilder: (context, i) {
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedImageIdx = i;
                                    });
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: selectedImageIdx == i
                                            ? const Color(0xFF012F6B)
                                            : Colors.transparent,
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        imageUrls[i],
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                            ),
                          ),
                        ),

                      // Company/Full Name with badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              companyOrFullName.isNotEmpty
                                  ? companyOrFullName
                                  : 'Loading...',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Inter',
                                color: Color(0xFF121212),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isVerified)
                            Padding(
                              padding: const EdgeInsets.only(left: 6.0),
                              child: Container(
                                width: 19,
                                height: 19,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF012F6B),
                                  borderRadius: BorderRadius.circular(9.5),
                                ),
                                child: const Icon(Icons.check, color: Colors.white, size: 12, weight: 800),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Post title
                      Text(
                        post.title,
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
                      const SizedBox(height: 8),
                      // Location
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF012F6B)),
                          const SizedBox(width: 4),
                          Text(post.location, style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Price
                      Text(
                        post.price != null && post.price!.isNotEmpty
                            ? '${widget.currency} ${post.price}/litre'
                            : '',
                        style: const TextStyle(fontSize: 16, color: Color(0xFF012F6B)),
                      ),
                      const SizedBox(height: 8),
                      // Description
                      Text(post.description, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                      const SizedBox(height: 12),
                      // Post Stats (likes, comments, views)
                      BlocBuilder<PostInteractionBloc, PostInteractionState>(
                        buildWhen: (prev, curr) => curr is PostStatsLoaded || curr is PostLikeUpdated,
                        builder: (context, interactionState) {
                          int likes = 0, comments = 0, views = 0;
                          bool isLiked = false;
                          if (interactionState is PostStatsLoaded) {
                            likes = interactionState.stats.likesCount;
                            comments = interactionState.stats.commentsCount;
                            views = interactionState.stats.viewsCount;
                            isLiked = interactionState.stats.isLiked;
                          }
                          if (interactionState is PostLikeUpdated) {
                            isLiked = interactionState.isLiked;
                          }
                          return Row(
                            children: [
                              IconButton(
                                icon: Icon(isLiked ? Icons.thumb_up : Icons.thumb_up_outlined, color: Colors.orange, size: 22),
                                onPressed: () {
                                  context.read<PostInteractionBloc>().add(TogglePostLikeEvent(widget.postId));
                                  context.read<PostInteractionBloc>().add(FetchPostStatsEvent(widget.postId));
                                  context.read<PostInteractionBloc>().add(FetchPostLikesEvent(widget.postId));
                                },
                              ),
                              InkWell(
                                onTap: () {
                                  _showLikesDialog(context);
                                },
                                child: Text('$likes Likes', style: const TextStyle(fontWeight: FontWeight.w500)),
                              ),
                              const SizedBox(width: 18),
                              const Icon(Icons.comment_outlined, color: Colors.blue, size: 22),
                              InkWell(
                                onTap: () {
                                  _showCommentsDialog(context);
                                },
                                child: Text('$comments Comments', style: const TextStyle(fontWeight: FontWeight.w500)),
                              ),
                              const Spacer(),
                              const Icon(Icons.remove_red_eye, color: Colors.grey, size: 18),
                              const SizedBox(width: 4),
                              Text('$views Views', style: const TextStyle(fontWeight: FontWeight.w500)),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 14),

                      // Comments List
                      BlocBuilder<PostInteractionBloc, PostInteractionState>(
                        buildWhen: (prev, curr) => curr is PostCommentsLoaded || curr is PostCommentCreated || curr is CommentDeleted || curr is CommentUpdated,
                        builder: (context, interactionState) {
                          List<PostComment> comments = [];
                          if (interactionState is PostCommentsLoaded) {
                            comments = interactionState.comments;
                          }
                          if (interactionState is PostCommentCreated ||
                              interactionState is CommentDeleted ||
                              interactionState is CommentUpdated) {
                            context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
                          }
                          return comments.isNotEmpty
                              ? _buildCommentsList(context, comments)
                              : const Padding(
                                  padding: EdgeInsets.all(12.0),
                                  child: Text('No comments yet.', style: TextStyle(color: Colors.grey)),
                                );
                        },
                      ),
                      // Comment input should always be at the bottom
                      const SizedBox(height: 18),
                      _buildAddCommentSection(context),
                    ],
                  ),
                ),
              );
            },
          );
        }
        if (state is PostOperationFailure) {
          return Center(child: Text(state.error, style: const TextStyle(color: Colors.red)));
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildAddCommentSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: widget.commentController,
              decoration: InputDecoration(
                hintText: "Add a comment...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.blue),
            onPressed: () {
              final text = widget.commentController.text.trim();
              if (text.isNotEmpty) {
                context.read<PostInteractionBloc>().add(CreateCommentEvent(postId: widget.postId, content: text));
                widget.commentController.clear();
                context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
                context.read<PostInteractionBloc>().add(FetchPostStatsEvent(widget.postId));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsList(BuildContext context, List<PostComment> comments) {
    final currentUserEmail = getCurrentUserEmail(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...comments.map((c) {
          final isOwner = (c.userEmail == currentUserEmail);
          return Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(c.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Text(_dateFormat(c.createdAt), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      if (isOwner)
                        IconButton(
                          icon: const Icon(Icons.edit, size: 18),
                          onPressed: () {
                            _showEditCommentDialog(context, c);
                          },
                        ),
                      if (isOwner)
                        IconButton(
                          icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                          onPressed: () {
                            _confirmDeleteComment(context, c.commentId);
                          },
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 28.0),
                    child: Text(c.content, style: const TextStyle(color: Colors.black87)),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(c.isLiked ? Icons.favorite : Icons.favorite_border, color: Colors.pink, size: 18),
                        onPressed: () {
                          context.read<PostInteractionBloc>().add(ToggleCommentLikeEvent(c.commentId));
                          context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
                        },
                      ),
                      Text('${c.likesCount}'),
                      IconButton(
                        icon: const Icon(Icons.reply, color: Colors.blue, size: 18),
                        onPressed: () {
                          _showReplyDialog(context, c.commentId);
                        },
                      ),
                      Text('${c.repliesCount} replies'),
                    ],
                  ),
                  if (c.replies.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 24.0),
                      child: Column(
                        children: c.replies.map((reply) {
                          final isReplyOwner = (reply.userEmail == currentUserEmail);
                          return ListTile(
                            leading: const Icon(Icons.subdirectory_arrow_right, size: 18, color: Colors.blueGrey),
                            title: Text(reply.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(reply.content),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(reply.isLiked ? Icons.favorite : Icons.favorite_border, color: Colors.pink, size: 16),
                                  onPressed: () {
                                    context.read<PostInteractionBloc>().add(ToggleCommentLikeEvent(reply.commentId));
                                    context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
                                  },
                                ),
                                if (isReplyOwner)
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 16),
                                    onPressed: () {
                                      _showEditCommentDialog(context, reply);
                                    },
                                  ),
                                if (isReplyOwner)
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                                    onPressed: () {
                                      _confirmDeleteComment(context, reply.commentId);
                                    },
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _confirmDeleteComment(BuildContext context, String commentId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<PostInteractionBloc>().add(DeleteCommentEvent(commentId));
              context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showLikesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Post Likes'),
        content: BlocBuilder<PostInteractionBloc, PostInteractionState>(
          buildWhen: (prev, curr) => curr is PostLikesLoaded,
          builder: (context, state) {
            if (state is PostLikesLoaded) {
              return SizedBox(
                height: 200,
                child: ListView(
                  children: state.likes.map((like) => ListTile(
                    leading: const Icon(Icons.person, color: Colors.orange),
                    title: Text(like.userName),
                    subtitle: Text(_dateFormat(like.createdAt)),
                  )).toList(),
                ),
              );
            }
            if (state is PostInteractionLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return const Text('No likes yet.');
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showCommentsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Comments'),
        content: BlocBuilder<PostInteractionBloc, PostInteractionState>(
          buildWhen: (prev, curr) => curr is PostCommentsLoaded,
          builder: (context, state) {
            if (state is PostCommentsLoaded) {
              return SizedBox(
                height: 300,
                width: 350,
                child: _buildCommentsList(context, state.comments),
              );
            }
            if (state is PostInteractionLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return const Text('No comments yet.');
          },
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showReplyDialog(BuildContext context, String parentCommentId) {
    final replyController = widget.replyControllers.putIfAbsent(parentCommentId, () => TextEditingController());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply to Comment'),
        content: TextField(
          controller: replyController,
          decoration: const InputDecoration(hintText: 'Type your reply...'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final text = replyController.text.trim();
              if (text.isNotEmpty) {
                context.read<PostInteractionBloc>().add(CreateCommentEvent(postId: widget.postId, content: text, parentCommentId: parentCommentId));
                replyController.clear();
                context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
                Navigator.pop(context);
              }
            },
            child: const Text('Reply'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  void _showEditCommentDialog(BuildContext context, PostComment comment) {
    final editController = TextEditingController(text: comment.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Comment'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(hintText: 'Edit your comment...'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final text = editController.text.trim();
              if (text.isNotEmpty) {
                context.read<PostInteractionBloc>().add(UpdateCommentEvent(comment.commentId, text));
                context.read<PostInteractionBloc>().add(FetchPostCommentsEvent(widget.postId));
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ],
      ),
    );
  }

  static String _dateFormat(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
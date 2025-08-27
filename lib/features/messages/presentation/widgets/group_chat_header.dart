import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/messages/domain/entities/user_entity.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_event.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_state.dart';

class GroupChatHeader extends StatelessWidget {
  final String groupName;
  final List<ChatUserEntity> participants;
  final List<String> typingUsers;

  const GroupChatHeader({
    Key? key,
    required this.groupName,
    required this.participants,
    required this.typingUsers,
  }) : super(key: key);

  void _showMembersModal(BuildContext context, MessengerBloc messengerBloc) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          minChildSize: 0.3,
          initialChildSize: 0.7,
          maxChildSize: 0.95,
          builder: (ctx2, scrollController) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    "Group Members",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF121212),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: participants.length,
                    itemBuilder: (context, index) {
                      final user = participants[index];
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.grey[400],
                          backgroundImage: user.profilePicture != null && user.profilePicture!.isNotEmpty
                              ? NetworkImage(user.profilePicture!)
                              : null,
                          child: user.profilePicture == null || user.profilePicture!.isEmpty
                              ? Text(
                                  user.displayName.isNotEmpty
                                      ? user.displayName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                )
                              : null,
                        ),
                        title: Text(
                          user.displayName,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color(0xFF121212),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: user.email.isNotEmpty
                            ? Text(
                                user.email,
                                style: const TextStyle(
                                    color: Colors.grey, fontSize: 13),
                              )
                            : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ModalChatButton(user: user, messengerBloc: messengerBloc),
                            IconButton(
                              icon: const Icon(Icons.account_circle_outlined, color: Color(0xFF012F6B)),
                              tooltip: "View Profile",
                              onPressed: () {
                                Navigator.of(context).pop(); // Close modal
                                // Only pass accId, not Account, router/ProfileVisitPage fetches it
                                context.push('/profile/${user.accId}');
                              },
                            ),
                          ],
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 16,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final messengerBloc = context.read<MessengerBloc>();
    return Container(
      width: 412,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFD1D1D1),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.group, size: 36, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      groupName,
                      style: const TextStyle(
                        color: Color(0xFF121212),
                        fontFamily: 'Inter',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showMembersModal(context, messengerBloc),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF012F6B),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Inter',
                      ),
                    ),
                    child: const Text('View Members'),
                  ),
                ],
              ),
              if (typingUsers.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 48, top: 4),
                  child: Text(
                    "${typingUsers.length == 1 ? 'Someone' : typingUsers.join(', ')} typing...",
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalChatButton extends StatefulWidget {
  final ChatUserEntity user;
  final MessengerBloc messengerBloc;

  const _ModalChatButton({
    Key? key,
    required this.user,
    required this.messengerBloc,
  }) : super(key: key);

  @override
  State<_ModalChatButton> createState() => _ModalChatButtonState();
}

class _ModalChatButtonState extends State<_ModalChatButton> {
  StreamSubscription? _stateSub;
  bool _navigated = false;

  @override
  void dispose() {
    _stateSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFF012F6B)),
      tooltip: "Chat",
      onPressed: () {
        Navigator.of(context).pop(); // Close modal
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );
        _stateSub?.cancel();
        _navigated = false;
        _stateSub = widget.messengerBloc.stream.listen((state) {
          debugPrint('[ModalChatButton] MessengerBloc state: $state');
          if (_navigated) return;
          if (state is ConversationLoaded) {
            _navigated = true;
            if (mounted) {
              Navigator.of(context, rootNavigator: true).pop(); // dismiss dialog
              context.push('/messages/chat', extra: {
                'conversation': state.conversation,
              });
            }
            _stateSub?.cancel();
          } else if (state is MessengerError) {
            _navigated = true;
            if (mounted) {
              Navigator.of(context, rootNavigator: true).pop(); // dismiss dialog
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Could not start chat: ${state.error}')),
              );
            }
            _stateSub?.cancel();
          }
        });
        widget.messengerBloc.add(LoadConversationWithUser(widget.user.accId));
      },
    );
  }
}
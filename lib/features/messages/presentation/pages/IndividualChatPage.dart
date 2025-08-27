import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/home/presentation/widgets/custom_bottom_nav.dart';
import 'package:petropal/features/messages/domain/entities/conversation_entity.dart';
import 'package:petropal/features/messages/domain/entities/message_entity.dart';
import 'package:petropal/features/messages/domain/entities/user_entity.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_state.dart';
import 'package:petropal/features/messages/presentation/bloc/websocket/messenger_websocket_service.dart';
import 'package:petropal/core/di/injection_container.dart';
import 'package:petropal/core/services/token_service.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_event.dart';
import 'package:petropal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:petropal/features/messages/presentation/widgets/individual_message_input.dart';
import 'package:petropal/features/messages/presentation/widgets/message_receiver_widget.dart';
import 'package:petropal/features/messages/presentation/widgets/message_sender_widget.dart';
import 'package:petropal/features/messages/presentation/widgets/individual_chat_header.dart';
import 'package:petropal/features/messages/presentation/widgets/group_chat_header.dart';

class IndividualChatPage extends StatefulWidget {
  final ConversationEntity conversation;
  const IndividualChatPage({super.key, required this.conversation});

  @override
  State<IndividualChatPage> createState() => _IndividualChatPageState();
}

class _IndividualChatPageState extends State<IndividualChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  MessengerWebSocketService? _ws;
  String? myAccId;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      myAccId = authState.user.accId;
      sl<TokenService>().getAccessToken().then((jwtToken) {
        if (jwtToken != null && jwtToken.isNotEmpty) {
          setState(() {
            _ws = MessengerWebSocketService(
              conversationId: widget.conversation.conversationId,
              wsBase: 'wss://petropal-v2-0.onrender.com/ws/chat/',
              jwtToken: jwtToken,
            );
          });
          context.read<MessengerBloc>().add(SubscribeChatWs(_ws!));
          context.read<MessengerBloc>().add(
            LoadMessages(widget.conversation.conversationId),
          );
          context.read<MessengerBloc>().add(
            MarkMessagesReadEvent(widget.conversation.conversationId),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    context.read<MessengerBloc>().add(UnsubscribeChatWs());
    _ws?.disconnect();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSend() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      _ws?.sendMessage(message: text, messageType: "text");
      _messageController.clear();
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }

  void _onTyping(bool isTyping) {
    _ws?.sendTyping(isTyping);
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    if (timestamp.day == now.day &&
        timestamp.month == now.month &&
        timestamp.year == now.year) {
      return "${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}";
    } else {
      return "${timestamp.month}/${timestamp.day}";
    }
  }

  String _formatDay(DateTime timestamp) {
    final now = DateTime.now();
    if (timestamp.year == now.year &&
        timestamp.month == now.month &&
        timestamp.day == now.day) {
      return "Today";
    }
    return "${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final isGroup = widget.conversation.isGroup;
    final groupName = widget.conversation.name ?? "Group";
    final List<ChatUserEntity> participants = widget.conversation.participants
        .cast<ChatUserEntity>();
    final ChatUserEntity otherUser = participants.firstWhere(
      (u) => u.accId != myAccId,
      orElse: () => participants.first,
    );
    return BlocConsumer<MessengerBloc, MessengerState>(
      listener: (context, state) {
        if (state is MessagesLoaded) {
          Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
        }
      },
      builder: (context, state) {
        List<MessageEntity> messages = [];
        List<String> typingUsers = [];

        if (state is MessagesLoaded) {
          messages = state.messages;
          typingUsers = state.typingUsers;
        }
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(100),
            child: isGroup
                ? GroupChatHeader(
                    groupName: groupName,
                    participants: participants,
                    typingUsers: typingUsers,
                  )
                : IndividualChatHeader(
                    otherUser: otherUser,
                    typingUsers: typingUsers,
                  ),
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      child: const Text(
                        'Start your conversation',
                        style: TextStyle(
                          color: Color(0xFF828282),
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        messages.isNotEmpty
                            ? _formatDay(messages.first.timestamp)
                            : 'Today',
                        style: const TextStyle(
                          color: Color(0xFF828282),
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: messages.length,
                    itemBuilder: (context, idx) {
                      final msg = messages[idx];
                      final isSentByMe = msg.sender.accId == myAccId;
                      if (isSentByMe) {
                        return MessageSenderWidget(
                          msg: msg,
                          formatTime: _formatTime,
                        );
                      } else {
                        return MessageReceiverWidget(
                          msg: msg,
                          otherUser: msg.sender, // always show sender for group
                          showSenderName: isGroup,
                        );
                      }
                    },
                  ),
                ),
              ),
              IndividualMessageInput(
                messageController: _messageController,
                onSend: _onSend,
                onTyping: _onTyping,
              ),
            ],
          ),
          bottomNavigationBar: CustomBottomNav(currentIndex: 5, onTap: (i) {}),
        );
      },
    );
  }
}

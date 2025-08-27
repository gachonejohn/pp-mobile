import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:petropal/features/messages/data/models/user_model.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_event.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_state.dart';
import 'package:petropal/features/messages/domain/entities/conversation_entity.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class MessengerPage extends StatefulWidget {
  const MessengerPage({super.key});

  @override
  State<MessengerPage> createState() => _MessengerPageState();
}

class _MessengerPageState extends State<MessengerPage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    context.read<MessengerBloc>().add(LoadConversations());
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            child: SvgPicture.string(
              '''<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
                <path d="M15.0001 19.9201L8.48009 13.4001C7.71009 12.6301 7.71009 11.3701 8.48009 10.6001L15.0001 4.08008" stroke="#323232" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
              </svg>''',
              width: 24,
              height: 24,
            ),
          ),
        ),
        title: const Text(
          'Messenger',
          style: TextStyle(
            color: Color(0xFF323232),
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.408,
            height: 1.25,
          ),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: const [
              Tab(text: "Chats"),
              Tab(text: "Groups"),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search bar (unchanged)
            Container(
              width: 380,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Color(0xFF012F6B),
                  width: 0.4,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search suppliers',
                        hintStyle: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                        prefixIcon: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          child: SvgPicture.string(
                            '''<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none">
                              <path d="M11 20C15.9706 20 20 15.9706 20 11C20 6.02944 15.9706 2 11 2C6.02944 2 2 6.02944 2 11C2 15.9706 6.02944 20 11 20Z" stroke="#636363" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                              <path d="M18.9299 20.6898C19.4599 22.2898 20.6699 22.4498 21.5999 21.0498C22.4499 19.7698 21.8899 18.7198 20.3499 18.7198C19.2099 18.7098 18.5699 19.5998 18.9299 20.6898Z" stroke="#636363" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                            </svg>''',
                            width: 24,
                            height: 24,
                          ),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Tab views: Chats & Groups
            Expanded(
              child: BlocBuilder<MessengerBloc, MessengerState>(
                builder: (context, state) {
                  if (state is MessengerLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ConversationsLoaded) {
                    final List<ConversationEntity> allConversations = state.conversations;
                    final List<ConversationEntity> chatConversations = allConversations.where((c) => !c.isGroup).toList();
                    final List<ConversationEntity> groupConversations = allConversations.where((c) => c.isGroup).toList();

                    return TabBarView(
                      controller: _tabController,
                      children: [
                        // Chats tab (1-to-1)
                        _ConversationList(
                          conversations: chatConversations,
                          isGroupTab: false,
                        ),
                        // Groups tab
                        _ConversationList(
                          conversations: groupConversations,
                          isGroupTab: true,
                        ),
                      ],
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ],
        ),
      ),
    );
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
}

class _ConversationList extends StatelessWidget {
  final List<ConversationEntity> conversations;
  final bool isGroupTab;

  const _ConversationList({
    required this.conversations,
    required this.isGroupTab,
  });

  @override
  Widget build(BuildContext context) {
    if (conversations.isEmpty) {
      return Center(
        child: Text(
          isGroupTab ? 'No groups yet!' : 'No messages yet!',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView.separated(
      itemCount: conversations.length,
      separatorBuilder: (context, index) => const SizedBox(height: 24),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        String? myAccId;
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          myAccId = authState.user.accId;
        }
        final participants = conversation.participants;
       final otherUser = !conversation.isGroup && participants.length > 1
    ? participants.firstWhere(
        (u) => u.accId != myAccId,
        orElse: () => participants.first as ChatUserModel,
      )
    : participants.isNotEmpty ? participants.first as ChatUserModel : null;
    
        final unread = conversation.unreadCount;
        final isTyping = conversation.typingUsers.any((u) => u.accId != (otherUser?.accId ?? ''));
        final isOnline = otherUser?.status == "online";


        return GestureDetector(
          onTap: () {
            context.push('/messages/chat', extra: {
              'conversation': conversation,
            });
          },
          child: Container(
            width: 380,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile/Logo
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: (conversation.isGroup)
                        ? Icon(Icons.group, size: 32, color: Colors.blue)
                        : otherUser?.profilePicture != null
                            ? Image.network(
                                otherUser!.profilePicture!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[300],
                                child: Center(
                                  child: Text(
                                    otherUser?.displayName.substring(0, 1).toUpperCase() ?? '',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                  ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            conversation.isGroup
                                ? (conversation.name ?? "Group")
                                : (otherUser?.displayName ?? ""),
                            style: const TextStyle(
                              color: Color(0xFF121212),
                              fontFamily: 'Inter',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 1.32,
                              letterSpacing: -0.14,
                            ),
                          ),
                          if (!conversation.isGroup && isOnline) ...[
                            const SizedBox(width: 4),
                            Icon(Icons.circle, color: Colors.green, size: 10),
                          ]
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 280,
                        child: Text(
                          isTyping
                              ? 'Typing...'
                              : conversation.lastMessage?.content ?? "",
                          style: const TextStyle(
                            color: Color(0xFF828282),
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            height: 1.42,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    // Time
                    Text(
                      conversation.lastMessage != null
                          ? _formatTime(conversation.lastMessage!.timestamp)
                          : "",
                      style: const TextStyle(
                        color: Color(0xFF828282),
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    // Unread badge
                    if (unread > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
}
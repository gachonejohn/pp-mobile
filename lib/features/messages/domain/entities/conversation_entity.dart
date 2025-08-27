import 'package:equatable/equatable.dart';
import 'user_entity.dart';
import 'message_entity.dart';
import 'typing_user_entity.dart';


class ConversationEntity extends Equatable {
  final String conversationId;
  final String? name;
  final bool isGroup;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChatUserEntity> participants;
  final MessageEntity? lastMessage;
  final int unreadCount;
  final List<TypingUserEntity> typingUsers;

  const ConversationEntity({
    required this.conversationId,
    this.name,
    required this.isGroup,
    required this.createdAt,
    required this.updatedAt,
    required this.participants,
    this.lastMessage,
    required this.unreadCount,
    this.typingUsers = const [],
  });

  @override
  List<Object?> get props => [
        conversationId,
        name,
        isGroup,
        createdAt,
        updatedAt,
        participants,
        lastMessage,
        unreadCount,
        typingUsers,
      ];
}
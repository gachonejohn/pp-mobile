import '../../domain/entities/conversation_entity.dart';
import 'message_model.dart';
import 'user_model.dart';
import 'typing_user_model.dart';

class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required String conversationId,
    String? name,
    required bool isGroup,
    required DateTime createdAt,
    required DateTime updatedAt,
    required List<ChatUserModel> participants,
    MessageModel? lastMessage,
    required int unreadCount,
    List<TypingUserModel> typingUsers = const [],
  }) : super(
          conversationId: conversationId,
          name: name,
          isGroup: isGroup,
          createdAt: createdAt,
          updatedAt: updatedAt,
          participants: participants,
          lastMessage: lastMessage,
          unreadCount: unreadCount,
          typingUsers: typingUsers,
        );

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      conversationId: json['conversation_id'] ?? '',
      name: json['name'],
      isGroup: json['is_group'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      participants: (json['participants'] as List<dynamic>? ?? [])
          .map((e) => ChatUserModel.fromJson(e))
          .toList(),
      lastMessage: json['last_message'] != null && json['last_message'] is Map
          ? MessageModel.fromJson(json['last_message'])
          : null,
      unreadCount: json['unread_count'] ?? 0,
      typingUsers: (json['typing_users'] as List<dynamic>? ?? [])
          .map((e) => TypingUserModel.fromJson(e))
          .toList(),
    );
  }
}
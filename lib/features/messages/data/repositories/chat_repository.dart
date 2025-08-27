import 'package:petropal/features/messages/domain/entities/conversation_entity.dart' show ConversationEntity;
import 'package:petropal/features/messages/domain/entities/message_entity.dart';


abstract class ChatRepository {
  Future<List<ConversationEntity>> getConversations();
  Future<ConversationEntity> getConversationWithUser(String userId);
  Future<ConversationEntity> getConversationById(String conversationId);
  Future<List<MessageEntity>> getMessagesInConversation(String conversationId);
  Future<MessageEntity> sendMessage({
    required String conversationId,
    required String messageContent,
    required String messageType,
    String? replyTo,
  });
  Future<void> markMessagesRead(String conversationId);
  Future<void> addReaction({required String messageId, required String reaction});
  Future<void> setTypingStatus({required String conversationId, required bool isTyping});
  Future<void> updateUserStatus({required String status});
}
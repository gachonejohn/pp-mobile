import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remote;

  ChatRepositoryImpl({required this.remote});

  @override
  Future<List<ConversationEntity>> getConversations() async {
    return await remote.getConversations();
  }

  @override
  Future<ConversationEntity> getConversationWithUser(String userId) async {
    return await remote.getConversationWithUser(userId);
  }

  @override
  Future<ConversationEntity> getConversationById(String conversationId) async {
    return await remote.getConversationById(conversationId);
  }

  @override
  Future<List<MessageEntity>> getMessagesInConversation(String conversationId) async {
    return await remote.getMessagesInConversation(conversationId);
  }

  @override
  Future<MessageEntity> sendMessage({
    required String conversationId,
    required String messageContent,
    required String messageType,
    String? replyTo,
  }) async {
    return await remote.sendMessage(
      conversationId: conversationId,
      messageContent: messageContent,
      messageType: messageType,
      replyTo: replyTo,
    );
  }

  @override
  Future<void> markMessagesRead(String conversationId) async {
    return await remote.markMessagesRead(conversationId);
  }

  @override
  Future<void> addReaction({required String messageId, required String reaction}) async {
    return await remote.addReaction(messageId: messageId, reaction: reaction);
  }

  @override
  Future<void> setTypingStatus({required String conversationId, required bool isTyping}) async {
    return await remote.setTypingStatus(conversationId: conversationId, isTyping: isTyping);
  }

  @override
  Future<void> updateUserStatus({required String status}) async {
    return await remote.updateUserStatus(status: status);
  }
}
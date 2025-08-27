import 'package:dio/dio.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ConversationModel>> getConversations();
  Future<ConversationModel> getConversationWithUser(String userId);
  Future<ConversationModel> getConversationById(String conversationId);
  Future<List<MessageModel>> getMessagesInConversation(String conversationId);
  Future<MessageModel> sendMessage({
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

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final Dio dio;

  ChatRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ConversationModel>> getConversations() async {
    final response = await dio.get('/conversations/');
    final data = response.data['results'] as List;
    return data.map((e) => ConversationModel.fromJson(e)).toList();
  }

  @override
  Future<ConversationModel> getConversationWithUser(String userId) async {
    final response = await dio.get('/conversations/with-user/$userId/');
    return ConversationModel.fromJson(response.data);
  }

  @override
  Future<ConversationModel> getConversationById(String conversationId) async {
    final response = await dio.get('/conversations/$conversationId/');
    return ConversationModel.fromJson(response.data);
  }

  @override
  Future<List<MessageModel>> getMessagesInConversation(String conversationId) async {
    final response = await dio.get('/conversations/$conversationId/messages/');
    final data = response.data['results'] as List;
    return data.map((e) => MessageModel.fromJson(e)).toList();
  }

  @override
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String messageContent,
    required String messageType,
    String? replyTo,
  }) async {
    final body = {
      "message_content": messageContent,
      "message_type": messageType,
      if (replyTo != null) "reply_to": replyTo,
    };
    final response = await dio.post('/conversations/$conversationId/messages/', data: body);
    return MessageModel.fromJson(response.data);
  }

  @override
  Future<void> markMessagesRead(String conversationId) async {
    await dio.post('/conversations/$conversationId/mark-read/');
  }

  @override
  Future<void> addReaction({
    required String messageId,
    required String reaction,
  }) async {
    await dio.post('/messages/$messageId/react/', data: {"reaction": reaction});
  }

  @override
  Future<void> setTypingStatus({
    required String conversationId,
    required bool isTyping,
  }) async {
    await dio.post('/conversations/$conversationId/typing/', data: {"is_typing": isTyping});
  }

  @override
  Future<void> updateUserStatus({required String status}) async {
    await dio.post('/status/', data: {"status": status});
  }
}
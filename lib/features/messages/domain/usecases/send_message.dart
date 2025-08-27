import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

import '../entities/message_entity.dart';

class SendMessage {
  final ChatRepository repository;

  SendMessage(this.repository);

  Future<MessageEntity> call({
    required String conversationId,
    required String messageContent,
    required String messageType,
    String? replyTo,
  }) {
    return repository.sendMessage(
      conversationId: conversationId,
      messageContent: messageContent,
      messageType: messageType,
      replyTo: replyTo,
    );
  }
}
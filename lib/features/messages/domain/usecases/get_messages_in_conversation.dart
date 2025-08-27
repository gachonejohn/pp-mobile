import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

import '../entities/message_entity.dart';

class GetMessagesInConversation {
  final ChatRepository repository;

  GetMessagesInConversation(this.repository);

  Future<List<MessageEntity>> call(String conversationId) {
    return repository.getMessagesInConversation(conversationId);
  }
}
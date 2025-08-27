import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

import '../entities/conversation_entity.dart';

class GetConversationWithUser {
  final ChatRepository repository;

  GetConversationWithUser(this.repository);

  Future<ConversationEntity> call(String userId) {
    return repository.getConversationWithUser(userId);
  }
}
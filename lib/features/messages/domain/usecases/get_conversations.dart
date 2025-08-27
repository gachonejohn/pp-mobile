import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

import '../entities/conversation_entity.dart';

class GetConversations {
  final ChatRepository repository;

  GetConversations(this.repository);

  Future<List<ConversationEntity>> call() {
    return repository.getConversations();
  }
}
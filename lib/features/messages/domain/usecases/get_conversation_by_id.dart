import 'package:petropal/features/messages/data/repositories/chat_repository.dart';
import '../entities/conversation_entity.dart';

class GetConversationById {
  final ChatRepository repository;

  GetConversationById(this.repository);

  Future<ConversationEntity> call(String conversationId) {
    return repository.getConversationById(conversationId);
  }
}
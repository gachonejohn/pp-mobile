
import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

class MarkMessagesRead {
  final ChatRepository repository;

  MarkMessagesRead(this.repository);

  Future<void> call(String conversationId) {
    return repository.markMessagesRead(conversationId);
  }
}
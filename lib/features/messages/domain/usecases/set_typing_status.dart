
import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

class SetTypingStatus {
  final ChatRepository repository;

  SetTypingStatus(this.repository);

  Future<void> call({required String conversationId, required bool isTyping}) {
    return repository.setTypingStatus(conversationId: conversationId, isTyping: isTyping);
  }
}
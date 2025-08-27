
import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

class AddReaction {
  final ChatRepository repository;

  AddReaction(this.repository);

  Future<void> call({required String messageId, required String reaction}) {
    return repository.addReaction(messageId: messageId, reaction: reaction);
  }
}
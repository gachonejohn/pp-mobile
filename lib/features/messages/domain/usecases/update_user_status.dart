
import 'package:petropal/features/messages/data/repositories/chat_repository.dart';

class UpdateUserStatus {
  final ChatRepository repository;

  UpdateUserStatus(this.repository);

  Future<void> call({required String status}) {
    return repository.updateUserStatus(status: status);
  }
}
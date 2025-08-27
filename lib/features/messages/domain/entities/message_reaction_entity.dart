import 'package:equatable/equatable.dart';
import 'user_entity.dart';

class MessageReactionEntity extends Equatable {
  final String reaction;
  final ChatUserEntity user;
  final DateTime createdAt;

  const MessageReactionEntity({
    required this.reaction,
    required this.user,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [reaction, user, createdAt];
}
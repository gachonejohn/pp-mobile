import 'package:equatable/equatable.dart';
import 'user_entity.dart';
import 'message_reaction_entity.dart';

class MessageEntity extends Equatable {
  final String messageId;
  final String content;
  final DateTime timestamp;
  final String messageType;
  final String? attachment;
  final ChatUserEntity sender;
  final bool isEdited;
  final DateTime? editedAt;
  final List<MessageReactionEntity> reactions;
  final Map<String, int> reactionCounts;
  final MessageEntity? replyTo;

  const MessageEntity({
    required this.messageId,
    required this.content,
    required this.timestamp,
    required this.messageType,
    this.attachment,
    required this.sender,
    required this.isEdited,
    this.editedAt,
    this.reactions = const [],
    this.reactionCounts = const {},
    this.replyTo,
  });

  @override
  List<Object?> get props => [
        messageId,
        content,
        timestamp,
        messageType,
        attachment,
        sender,
        isEdited,
        editedAt,
        reactions,
        reactionCounts,
        replyTo,
      ];
}
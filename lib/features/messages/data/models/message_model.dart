import '../../domain/entities/message_entity.dart';
import 'user_model.dart';
import 'message_reaction_model.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required String messageId,
    required String content,
    required DateTime timestamp,
    required String messageType,
    String? attachment,
    required ChatUserModel sender,
    required bool isEdited,
    DateTime? editedAt,
    List<MessageReactionModel> reactions = const [],
    Map<String, int> reactionCounts = const {},
    MessageModel? replyTo,
  }) : super(
          messageId: messageId,
          content: content,
          timestamp: timestamp,
          messageType: messageType,
          attachment: attachment,
          sender: sender,
          isEdited: isEdited,
          editedAt: editedAt,
          reactions: reactions,
          reactionCounts: reactionCounts,
          replyTo: replyTo,
        );

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      messageId: json['message_id'] ?? '',
      content: json['content'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
      messageType: json['message_type'] ?? 'text',
      attachment: json['attachment'],
      sender: ChatUserModel.fromJson(json['sender'] ?? {}),
      isEdited: json['is_edited'] ?? false,
      editedAt: json['edited_at'] != null ? DateTime.tryParse(json['edited_at']) : null,
      reactions: (json['reactions'] as List<dynamic>?)
              ?.map((x) => MessageReactionModel.fromJson(x))
              .toList() ??
          [],
      reactionCounts: Map<String, int>.from(json['reaction_counts'] ?? {}),
      replyTo: json['reply_to'] != null && json['reply_to'] is Map
          ? MessageModel.fromJson(json['reply_to'])
          : null,
    );
  }
}
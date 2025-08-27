import '../../domain/entities/message_reaction_entity.dart';
import 'user_model.dart';

class MessageReactionModel extends MessageReactionEntity {
  const MessageReactionModel({
    required String reaction,
    required ChatUserModel user,
    required DateTime createdAt,
  }) : super(
          reaction: reaction,
          user: user,
          createdAt: createdAt,
        );

  factory MessageReactionModel.fromJson(Map<String, dynamic> json) {
    return MessageReactionModel(
      reaction: json['reaction'] ?? '',
      user: ChatUserModel.fromJson(json['user'] ?? {}),
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
import '../../domain/entities/typing_user_entity.dart';

class TypingUserModel extends TypingUserEntity {
  const TypingUserModel({
    required String accId,
    required String displayName,
  }) : super(accId: accId, displayName: displayName);

  factory TypingUserModel.fromJson(Map<String, dynamic> json) {
    return TypingUserModel(
      accId: json['acc_id'] ?? '',
      displayName: json['display_name'] ?? '',
    );
  }
}
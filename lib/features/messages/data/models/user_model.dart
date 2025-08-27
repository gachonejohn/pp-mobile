import '../../domain/entities/user_entity.dart';

class ChatUserModel extends ChatUserEntity {
  const ChatUserModel({
    required String accId,
    required String email,
    required String displayName,
    String? profilePicture,
    String? status,
    DateTime? lastSeen,
  }) : super(
          accId: accId,
          email: email,
          displayName: displayName,
          profilePicture: profilePicture,
          status: status,
          lastSeen: lastSeen,
        );

  factory ChatUserModel.fromJson(Map<String, dynamic> json) {
    return ChatUserModel(
      accId: json['acc_id']?.toString() ?? '',
      email: json['email'] ?? '',
      displayName: json['display_name'] ?? '',
      profilePicture: json['profile_picture'],
      status: json['status'] != null && json['status'] is Map
          ? json['status']['status']?.toString()
          : null,
      lastSeen: json['status'] != null &&
              json['status'] is Map &&
              json['status']['last_seen'] != null
          ? DateTime.tryParse(json['status']['last_seen'].toString())
          : null,
    );
  }
}
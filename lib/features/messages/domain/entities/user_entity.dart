import 'package:equatable/equatable.dart';

class ChatUserEntity extends Equatable {
  final String accId;
  final String email;
  final String displayName;
  final String? profilePicture;
  final String? status;
  final DateTime? lastSeen;

  const ChatUserEntity({
    required this.accId,
    required this.email,
    required this.displayName,
    this.profilePicture,
    this.status,
    this.lastSeen,
  });

  @override
  List<Object?> get props => [
        accId,
        email,
        displayName,
        profilePicture,
        status,
        lastSeen,
      ];
}
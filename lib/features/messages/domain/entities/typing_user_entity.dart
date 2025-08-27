import 'package:equatable/equatable.dart';

class TypingUserEntity extends Equatable {
  final String accId;
  final String displayName;

  const TypingUserEntity({
    required this.accId,
    required this.displayName,
  });

  @override
  List<Object?> get props => [accId, displayName];
}
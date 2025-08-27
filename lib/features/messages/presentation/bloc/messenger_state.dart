import 'package:equatable/equatable.dart';
import '../../domain/entities/conversation_entity.dart';
import '../../domain/entities/message_entity.dart';

abstract class MessengerState extends Equatable {
  const MessengerState();
  @override
  List<Object?> get props => [];
}

class MessengerInitial extends MessengerState {}

class MessengerLoading extends MessengerState {}

class ConversationsLoaded extends MessengerState {
  final List<ConversationEntity> conversations;
  const ConversationsLoaded(this.conversations);
  @override
  List<Object?> get props => [conversations];
}

class ConversationLoaded extends MessengerState {
  final ConversationEntity conversation;
  const ConversationLoaded(this.conversation);
  @override
  List<Object?> get props => [conversation];
}

class MessagesLoaded extends MessengerState {
  final List<MessageEntity> messages;
  final List<String> typingUsers; // <-- add this
  final Map<String, String> userStatus; // <-- add this

  const MessagesLoaded(
    this.messages, {
    this.typingUsers = const [],
    this.userStatus = const {},
  });

  @override
  List<Object?> get props => [messages, typingUsers, userStatus];
}

class MessageSent extends MessengerState {
  final MessageEntity message;
  const MessageSent(this.message);
  @override
  List<Object?> get props => [message];
}

class MessagesMarkedRead extends MessengerState {}

class ReactionAdded extends MessengerState {}

class TypingStatusSet extends MessengerState {}

class UserStatusUpdated extends MessengerState {}

class MessengerError extends MessengerState {
  final String error;
  const MessengerError(this.error);
  @override
  List<Object?> get props => [error];
}
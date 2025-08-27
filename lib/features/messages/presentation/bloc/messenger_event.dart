import 'package:equatable/equatable.dart';
import 'package:petropal/features/messages/presentation/bloc/websocket/messenger_websocket_service.dart';

abstract class MessengerEvent extends Equatable {
  const MessengerEvent();
  @override
  List<Object?> get props => [];
}

class LoadConversations extends MessengerEvent {}

class LoadConversationWithUser extends MessengerEvent {
  final String userId;
  const LoadConversationWithUser(this.userId);
  @override
  List<Object?> get props => [userId];
}

class LoadConversationById extends MessengerEvent {
  final String conversationId;
  const LoadConversationById(this.conversationId);
  @override
  List<Object?> get props => [conversationId];
}

class LoadMessages extends MessengerEvent {
  final String conversationId;
  const LoadMessages(this.conversationId);
  @override
  List<Object?> get props => [conversationId];
}

class SendMessageEvent extends MessengerEvent {
  final String conversationId;
  final String messageContent;
  final String messageType;
  final String? replyTo;

  const SendMessageEvent({
    required this.conversationId,
    required this.messageContent,
    required this.messageType,
    this.replyTo,
  });
  @override
  List<Object?> get props => [conversationId, messageContent, messageType, replyTo];
}

class MarkMessagesReadEvent extends MessengerEvent {
  final String conversationId;
  const MarkMessagesReadEvent(this.conversationId);
  @override
  List<Object?> get props => [conversationId];
}

class AddReactionEvent extends MessengerEvent {
  final String messageId;
  final String reaction;
  const AddReactionEvent({required this.messageId, required this.reaction});
  @override
  List<Object?> get props => [messageId, reaction];
}

class SetTypingStatusEvent extends MessengerEvent {
  final String conversationId;
  final bool isTyping;
  const SetTypingStatusEvent({required this.conversationId, required this.isTyping});
  @override
  List<Object?> get props => [conversationId, isTyping];
}

class UpdateUserStatusEvent extends MessengerEvent {
  final String status;
  const UpdateUserStatusEvent(this.status);
  @override
  List<Object?> get props => [status];
}

// WebSocket integration events
class SubscribeChatWs extends MessengerEvent {
  final MessengerWebSocketService ws;
  const SubscribeChatWs(this.ws);
  @override
  List<Object?> get props => [ws];
}
class UnsubscribeChatWs extends MessengerEvent {}
class WsChatMessageReceived extends MessengerEvent {
  final dynamic jsonMessage;
  const WsChatMessageReceived(this.jsonMessage);
  @override
  List<Object?> get props => [jsonMessage];
}
class WsTypingReceived extends MessengerEvent {
  final String userId;
  final bool isTyping;
  const WsTypingReceived({required this.userId, required this.isTyping});
  @override
  List<Object?> get props => [userId, isTyping];
}
class WsStatusReceived extends MessengerEvent {
  final String userId;
  final String status;
  const WsStatusReceived({required this.userId, required this.status});
  @override
  List<Object?> get props => [userId, status];
}
class WsReadReceiptReceived extends MessengerEvent {
  final String messageId;
  final String userId;
  final String readAt;
  const WsReadReceiptReceived({required this.messageId, required this.userId, required this.readAt});
  @override
  List<Object?> get props => [messageId, userId, readAt];
}
class WsReactionReceived extends MessengerEvent {
  final String messageId;
  final String userId;
  final String reaction;
  final String action;
  const WsReactionReceived({required this.messageId, required this.userId, required this.reaction, required this.action});
  @override
  List<Object?> get props => [messageId, userId, reaction, action];
}
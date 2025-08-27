import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:petropal/features/messages/domain/usecases/get_conversation_by_id.dart';
import 'package:petropal/features/messages/presentation/bloc/websocket/messenger_websocket_service.dart';
import 'messenger_event.dart';
import 'messenger_state.dart';
import '../../domain/usecases/get_conversations.dart';
import '../../domain/usecases/get_conversation_with_user.dart';
import '../../domain/usecases/get_messages_in_conversation.dart';
import '../../domain/usecases/send_message.dart';
import '../../domain/usecases/mark_messages_read.dart';
import '../../domain/usecases/add_reaction.dart';
import '../../domain/usecases/set_typing_status.dart';
import '../../domain/usecases/update_user_status.dart';
import '../../data/models/message_model.dart';

class MessengerBloc extends Bloc<MessengerEvent, MessengerState> {
  final GetConversations getConversationsUseCase;
  final GetConversationWithUser getConversationWithUserUseCase;
  final GetConversationById getConversationByIdUseCase;
  final GetMessagesInConversation getMessagesInConversationUseCase;
  final SendMessage sendMessageUseCase;
  final MarkMessagesRead markMessagesReadUseCase;
  final AddReaction addReactionUseCase;
  final SetTypingStatus setTypingStatusUseCase;
  final UpdateUserStatus updateUserStatusUseCase;

  MessengerWebSocketService? _ws;
  StreamSubscription? _wsSub;

  List<MessageModel> _messages = [];
  List<String> _typingUsers = [];
  Map<String, String> _userStatus = {}; // userId -> status

  MessengerBloc({
    required this.getConversationsUseCase,
    required this.getConversationWithUserUseCase,
    required this.getConversationByIdUseCase,
    required this.getMessagesInConversationUseCase,
    required this.sendMessageUseCase,
    required this.markMessagesReadUseCase,
    required this.addReactionUseCase,
    required this.setTypingStatusUseCase,
    required this.updateUserStatusUseCase,
  }) : super(MessengerInitial()) {
    on<LoadConversations>((event, emit) async {
      emit(MessengerLoading());
      try {
        final conversations = await getConversationsUseCase();
        emit(ConversationsLoaded(conversations));
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<LoadConversationWithUser>((event, emit) async {
      emit(MessengerLoading());
      try {
        final conversation = await getConversationWithUserUseCase(event.userId);
        emit(ConversationLoaded(conversation));
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<LoadConversationById>((event, emit) async {
      emit(MessengerLoading());
      try {
        final conversation = await getConversationByIdUseCase(event.conversationId);
        emit(ConversationLoaded(conversation));
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<LoadMessages>((event, emit) async {
      emit(MessengerLoading());
      try {
        final messages = await getMessagesInConversationUseCase(event.conversationId);
        _messages = messages.cast<MessageModel>();
        // Ensure messages are sorted oldest to newest
        _messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
        emit(MessagesLoaded(_messages));
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<SendMessageEvent>((event, emit) async {
      try {
        final message = await sendMessageUseCase(
          conversationId: event.conversationId,
          messageContent: event.messageContent,
          messageType: event.messageType,
          replyTo: event.replyTo,
        );
        emit(MessageSent(message));
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<MarkMessagesReadEvent>((event, emit) async {
      try {
        await markMessagesReadUseCase(event.conversationId);
        emit(MessagesMarkedRead());
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<AddReactionEvent>((event, emit) async {
      try {
        await addReactionUseCase(messageId: event.messageId, reaction: event.reaction);
        emit(ReactionAdded());
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<SetTypingStatusEvent>((event, emit) async {
      try {
        await setTypingStatusUseCase(
          conversationId: event.conversationId,
          isTyping: event.isTyping,
        );
        emit(TypingStatusSet());
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    on<UpdateUserStatusEvent>((event, emit) async {
      try {
        await updateUserStatusUseCase(status: event.status);
        emit(UserStatusUpdated());
      } catch (e) {
        emit(MessengerError(e.toString()));
      }
    });

    // WebSocket integration
    on<SubscribeChatWs>((event, emit) async {
      _ws?.disconnect();
      _ws = event.ws;
      _ws?.connect();
      _wsSub = _ws!.stream.listen((wsEvent) {
        switch (wsEvent.type) {
          case ChatWsEventType.chatMessage:
            add(WsChatMessageReceived(wsEvent.payload));
            break;
          case ChatWsEventType.userTyping:
            add(WsTypingReceived(
              userId: wsEvent.payload['user_id'],
              isTyping: wsEvent.payload['is_typing'],
            ));
            break;
          case ChatWsEventType.userStatus:
            add(WsStatusReceived(
              userId: wsEvent.payload['user_id'],
              status: wsEvent.payload['status'],
            ));
            break;
          case ChatWsEventType.readReceipt:
            add(WsReadReceiptReceived(
              messageId: wsEvent.payload['message_id'],
              userId: wsEvent.payload['user_id'],
              readAt: wsEvent.payload['read_at'],
            ));
            break;
          case ChatWsEventType.reaction:
            add(WsReactionReceived(
              messageId: wsEvent.payload['message_id'],
              userId: wsEvent.payload['user_id'],
              reaction: wsEvent.payload['reaction'],
              action: wsEvent.payload['action'],
            ));
            break;
          default:
            break;
        }
      });
    });

    on<UnsubscribeChatWs>((event, emit) async {
      await _wsSub?.cancel();
      _ws?.disconnect();
      _ws = null;
    });

    on<WsChatMessageReceived>((event, emit) async {
      final message = MessageModel.fromJson(event.jsonMessage);
      _messages.add(message); // CORRECT: adds new message at bottom
      emit(MessagesLoaded(_messages));
    });

    on<WsTypingReceived>((event, emit) async {
      if (event.isTyping) {
        if (!_typingUsers.contains(event.userId)) {
          _typingUsers.add(event.userId);
        }
      } else {
        _typingUsers.remove(event.userId);
      }
      emit(MessagesLoaded(_messages, typingUsers: List.from(_typingUsers)));
    });

    on<WsStatusReceived>((event, emit) async {
      _userStatus[event.userId] = event.status;
      emit(MessagesLoaded(_messages, userStatus: Map.from(_userStatus)));
    });

    on<WsReadReceiptReceived>((event, emit) async {
      // Optionally update local message state as "read"
      emit(MessagesLoaded(_messages));
    });

    on<WsReactionReceived>((event, emit) async {
      // Optionally update message reactions in _messages
      emit(MessagesLoaded(_messages));
    });
  }

  @override
  Future<void> close() {
    _wsSub?.cancel();
    _ws?.disconnect();
    return super.close();
  }
}
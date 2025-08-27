import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

enum ChatWsEventType {
  chatMessage,
  reaction,
  readReceipt,
  userTyping,
  userStatus,
  error,
  pong,
}

class ChatWsEvent {
  final ChatWsEventType type;
  final dynamic payload;
  ChatWsEvent(this.type, {this.payload});
}

class MessengerWebSocketService {
  final String conversationId;
  final String wsBase; 
  final String jwtToken; 
  WebSocketChannel? _channel;
  final _controller = StreamController<ChatWsEvent>.broadcast();

  Stream<ChatWsEvent> get stream => _controller.stream;

  MessengerWebSocketService(
      {required this.conversationId,
    required this.wsBase,
    required this.jwtToken, 
    });

  void connect() {
    final url = '$wsBase$conversationId/?token=$jwtToken'; 
    print('[WebSocket] Connecting to: $url');
    _channel = WebSocketChannel.connect(Uri.parse(url));
    _channel!.stream.listen((data) {
      print('[WebSocket] Data received: $data');
      final jsonData = json.decode(data);
      switch (jsonData['type']) {
        case 'chat_message':
          _controller.add(ChatWsEvent(ChatWsEventType.chatMessage,
              payload: jsonData['message']));
          break;
        case 'reaction':
          _controller
              .add(ChatWsEvent(ChatWsEventType.reaction, payload: jsonData));
          break;
        case 'read_receipt':
          _controller
              .add(ChatWsEvent(ChatWsEventType.readReceipt, payload: jsonData));
          break;
        case 'user_typing':
          _controller
              .add(ChatWsEvent(ChatWsEventType.userTyping, payload: jsonData));
          break;
        case 'user_status':
          _controller
              .add(ChatWsEvent(ChatWsEventType.userStatus, payload: jsonData));
          break;
        case 'pong':
          break;
        case 'error':
          _controller.add(
              ChatWsEvent(ChatWsEventType.error, payload: jsonData['message']));
          break;
        default:
          break;
      }
    }, onDone: () {
      print('[WebSocket] Connection closed.');
    }, onError: (error) {
      print('[WebSocket] Error: $error');
    });
  }

  void disconnect() {
    print('[WebSocket] Disconnecting from: $wsBase$conversationId/');
    _channel?.sink.close();
  }

  void sendMessage({
    required String message,
    String? replyTo,
    String messageType = 'text',
    String? attachment,
  }) {
    final data = {
      "type": "chat_message",
      "message": message,
      "reply_to": replyTo,
      "message_type": messageType,
      "attachment": attachment,
    };
    print('[WebSocket] Sending message: ${jsonEncode(data)}');
    _channel?.sink.add(jsonEncode(data));
  }

  void sendTyping(bool isTyping) {
    final data = {
      "type": "user_typing",
      "is_typing": isTyping,
    };
    print('[WebSocket] Sending typing: ${jsonEncode(data)}');
    _channel?.sink.add(jsonEncode(data));
  }

  void sendReadReceipt(String messageId) {
    final data = {
      "type": "read_receipt",
      "message_id": messageId,
    };
    print('[WebSocket] Sending read receipt: ${jsonEncode(data)}');
    _channel?.sink.add(jsonEncode(data));
  }

  void sendReaction(String messageId, String reaction) {
    final data = {
      "type": "reaction",
      "message_id": messageId,
      "reaction": reaction,
    };
    print('[WebSocket] Sending reaction: ${jsonEncode(data)}');
    _channel?.sink.add(jsonEncode(data));
  }

  void sendPing() {
    final data = {"type": "ping"};
    print('[WebSocket] Sending ping: ${jsonEncode(data)}');
    _channel?.sink.add(jsonEncode(data));
  }
}

import 'package:flutter/material.dart';
import 'package:petropal/features/messages/domain/entities/message_entity.dart';

class MessageSenderWidget extends StatelessWidget {
  final MessageEntity msg;
  final String Function(DateTime) formatTime;

  const MessageSenderWidget({
    Key? key,
    required this.msg,
    required this.formatTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 250),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFFF8F8F8),
            ),
            child: Text(
              msg.content,
              style: const TextStyle(
                color: Color(0xFF121212),
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 4, right: 8),
            child: Text(
              formatTime(msg.timestamp),
              style: const TextStyle(
                color: Color(0xFF828282),
                fontFamily: 'Inter',
                fontSize: 10,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
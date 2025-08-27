import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/core/di/injection_container.dart';
import 'package:petropal/features/messages/domain/entities/conversation_entity.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';
import 'package:petropal/features/messages/presentation/pages/IndividualChatPage.dart';


class IndividualChatPageProvider extends StatelessWidget {
  final ConversationEntity conversation;
  const IndividualChatPageProvider({super.key, required this.conversation});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MessengerBloc>(
      create: (_) => sl<MessengerBloc>(),
      child: IndividualChatPage(conversation: conversation),
    );
  }
}
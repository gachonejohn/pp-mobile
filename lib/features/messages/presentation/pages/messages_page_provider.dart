import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:petropal/core/di/injection_container.dart';
import 'package:petropal/features/messages/presentation/bloc/messenger_bloc.dart';

import 'MessengerPage.dart';

class MessagesPageProvider extends StatelessWidget {
  const MessagesPageProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MessengerBloc>(
      create: (_) => sl<MessengerBloc>(),
      child: const MessengerPage(),
    );
  }
}
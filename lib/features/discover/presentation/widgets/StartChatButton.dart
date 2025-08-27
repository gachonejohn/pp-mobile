import 'package:go_router/go_router.dart';
// lib/features/discover/presentation/widgets/start_chat_button.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../profile/domain/entities/account.dart';
// BLoC and DI imports
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../messages/presentation/bloc/messenger_bloc.dart';
import '../../../messages/presentation/bloc/messenger_event.dart';
import '../../../messages/presentation/bloc/messenger_state.dart';
import '../../../messages/domain/entities/conversation_entity.dart';
import '../../../messages/presentation/pages/IndividualChatPage.dart';
import 'dart:async';

class StartChatButton extends StatelessWidget {
  final Account account;
  final VoidCallback? onPressed;

  const StartChatButton({
    super.key,
    required this.account,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final profile = account.profile;
    final companyName = profile?.companyName ?? account.fullName;
    final profilePicture = profile?.profilePicture ?? '';

    return Container(
      width: 380,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFFF8C00),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (onPressed != null) {
              onPressed!();
            } else {
              // Show dialog/loading while finding/creating conversation and navigating
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator()),
              );
              // Dispatch LoadConversationWithUser event and listen for result (temporary bloc listener)
              final messengerBloc = context.read<MessengerBloc>();
              final accId = account.accId;
              late final StreamSubscription sub;
              sub = messengerBloc.stream.listen((state) {
                if (state is ConversationLoaded) {
                  Navigator.of(context, rootNavigator: true).pop(); // dismiss dialog
                  sub.cancel();
                  // Navigate to IndividualChatPage with conversation AND required extras
                  context.push('/messages/chat', extra: {
                    'conversation': state.conversation,
                    'companyName': companyName,
                    'companyLogo': profilePicture,
                    'isVerified': account.isVerified,
                    'activeStatus': 'Active now',
                  });
                } else if (state is MessengerError) {
                  Navigator.of(context, rootNavigator: true).pop();
                  sub.cancel();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not start chat: ${state.error}')),
                  );
                }
              });
              messengerBloc.add(LoadConversationWithUser(accId));
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.string(
                '''<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 20 20" fill="none">
                  <path d="M10.0081 1.5834C14.6176 1.58355 18.3498 5.2301 18.3499 9.65578C18.3498 14.0801 14.6031 17.7274 9.9984 17.7274C9.2214 17.7274 8.4832 17.6288 7.7725 17.4397C7.6662 17.4114 7.5555 17.4072 7.4481 17.4265L7.342 17.4531L4.7047 18.3346L4.8421 16.456C4.8596 16.2115 4.7567 15.9733 4.5658 15.8188C2.7330 14.3361 1.5832 12.1271 1.58314 9.65578C1.58314 5.23158 5.31577 1.5834 10.0081 1.5834Z" stroke="white" stroke-width="1.5" stroke-linejoin="round"/>
                  <path d="M8.458 7.32974C8.5127 7.33835 8.5646 7.34699 8.6290 7.35558C9.5233 7.5469 10.4377 8.3635 11.1411 8.8505C11.5330 9.1285 11.8646 9.1025 12.2565 8.8420C13.0905 8.2683 13.9546 7.7205 14.8230 7.1556C15.0399 6.9992 15.2667 6.8342 15.5624 7.0426C15.8881 7.2685 15.6829 7.5122 15.5221 7.7378C14.6781 8.9025 13.8440 10.0671 12.9900 11.2228C12.4072 11.8794 11.5832 11.9921 10.6988 11.4278C10.0860 10.9991 9.4530 10.5968 8.8357 10.1658C8.4481 9.8876 8.1166 9.9221 7.7350 10.1826C6.8906 10.7563 6.0361 11.3041 5.1816 11.8688C4.9647 12.0252 4.7244 12.1901 4.4287 11.9816C4.1030 11.7558 4.2690 11.5121 4.4459 11.2839C5.3233 10.0847 6.1585 8.8846 7.0362 7.68643C7.3529 7.2349 7.8953 6.9917 8.458 7.32974Z" fill="white"/>
                </svg>''',
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 6),
              const Text(
                'Chat',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
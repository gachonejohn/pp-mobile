import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_bloc.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_event.dart';
import 'package:petropal/features/post/presentation/bloc/interactions/post_interaction_state.dart';

class ShareWidget extends StatefulWidget {
  final String postId;
  final BuildContext parentContext;

  const ShareWidget(
      {Key? key, required this.postId, required this.parentContext})
      : super(key: key);

  @override
  State<ShareWidget> createState() => _ShareWidgetState();
}

class _ShareWidgetState extends State<ShareWidget> {
  String selectedMethod = 'whatsapp';
  late TextEditingController messageController;

  @override
  void initState() {
    super.initState();
    messageController = TextEditingController();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  // Helper to get icon for share method
  Widget _shareOptionIcon(String method) {
    switch (method) {
      case 'copy_link':
        return const Icon(Icons.link, size: 18, color: Color(0xFF545454));
      case 'facebook':
        return Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
              shape: BoxShape.circle, color: Color(0xFF1877F3)),
          child: const Center(
              child: Icon(Icons.facebook, color: Colors.white, size: 14)),
        );
      case 'share_x':
        return Container(
          width: 18,
          height: 18,
          child: const Center(
              child: Text('X',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black))),
        );
      case 'linkedin':
        return Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
              shape: BoxShape.circle, color: Color(0xFF0A66C2)),
          child: const Center(
            child: Text('in',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    letterSpacing: 0.5)),
          ),
        );
      case 'telegram':
        return const Icon(Icons.send, size: 18, color: Color(0xFF0088cc));
      case 'whatsapp':
        return Icon(Icons.chat,
            size: 18,
            color: const Color(0xFF25D366)); // Fallback for WhatsApp icon
      case 'direct_link':
        return const Icon(Icons.link, size: 18, color: Color(0xFF545454));
      default:
        return const Icon(Icons.share, size: 18);
    }
  }

  // Helper to get label for share method
  String _shareOptionLabel(String method) {
    switch (method) {
      case 'copy_link':
        return 'Copy link';
      case 'facebook':
        return 'Facebook';
      case 'share_x':
        return 'Twitter';
      case 'linkedin':
        return 'LinkedIn';
      case 'telegram':
        return 'Telegram';
      case 'whatsapp':
        return 'WhatsApp';
      case 'direct_link':
        return 'Direct Link';
      default:
        return method;
    }
  }

  // All share options, grouped as per image and requirements
  final List<String> mainOptions = [
    'linkedin',
    'whatsapp',
    'telegram',
  ];
  final List<String> otherOptions = [
    'copy_link',
    'facebook',
    'share_x',
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 8,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Share on",
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.grey[600],
                        letterSpacing: 0.1),
                  ),
                ),
              ),
              // Main options (LinkedIn, WhatsApp, Telegram)
              ...mainOptions.map((method) => _ShareOptionTile(
                  icon: _shareOptionIcon(method),
                  label: _shareOptionLabel(method),
                  selected: selectedMethod == method,
                  onTap: () {
                    setState(() {
                      selectedMethod = method;
                    });
                  })),
              const Divider(height: 24, indent: 12, endIndent: 12),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Other options",
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.grey[600],
                        letterSpacing: 0.1),
                  ),
                ),
              ),
              // Other options (Copy Link, Facebook, Twitter)
              ...otherOptions.map((method) => _ShareOptionTile(
                  icon: _shareOptionIcon(method),
                  label: _shareOptionLabel(method),
                  selected: selectedMethod == method,
                  onTap: () {
                    setState(() {
                      selectedMethod = method;
                    });
                  })),
              // Message textfield
              Padding(
                padding: const EdgeInsets.only(
                    left: 20, right: 20, top: 10, bottom: 2),
                child: TextField(
                  controller: messageController,
                  maxLines: 2,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Add a message (optional)',
                    filled: true,
                    fillColor: const Color(0xFFF6F6F6),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              // Action buttons
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4, right: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Cancel'),
                    ),
                    BlocConsumer<PostInteractionBloc, PostInteractionState>(
                      listener: (blocContext, state) async {
                        if (state is PostShareSuccess) {
                          final url = state.share.shareUrl;
                          if (selectedMethod == 'copy_link') {
                            await Clipboard.setData(ClipboardData(text: url));
                            ScaffoldMessenger.of(widget.parentContext)
                                .showSnackBar(
                              const SnackBar(
                                  content: Text('Link copied to clipboard!')),
                            );
                          } else {
                            if (await canLaunchUrl(Uri.parse(url))) {
                              await launchUrl(Uri.parse(url),
                                  mode: LaunchMode.externalApplication);
                            } else {
                              ScaffoldMessenger.of(widget.parentContext)
                                  .showSnackBar(
                                SnackBar(
                                    content: Text('Could not launch: $url')),
                              );
                            }
                          }
                          Navigator.pop(context); // Close dialog
                        }
                        if (state is PostShareError) {
                          ScaffoldMessenger.of(widget.parentContext)
                              .showSnackBar(
                            SnackBar(content: Text(state.error)),
                          );
                        }
                      },
                      builder: (blocContext, state) {
                        if (state is PostShareLoading) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24),
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        }
                        return ElevatedButton(
                          onPressed: () {
                            blocContext.read<PostInteractionBloc>().add(
                                  SharePostEvent(widget.postId, selectedMethod,
                                      messageController.text),
                                );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            minimumSize: const Size(78, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          child: const Text(
                            'Share',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14),
                          ),
                        );
                      },
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareOptionTile extends StatelessWidget {
  final Widget icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ShareOptionTile({
    Key? key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFE8F0FE) : Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            children: [
              icon,
              const SizedBox(width: 11),
              Text(label,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.bold : FontWeight.w400,
                    fontSize: 14,
                    color: selected ? Colors.black : Colors.grey[900],
                  )),
              const Spacer(),
              if (selected) Icon(Icons.check, size: 16, color: Colors.blue[700])
            ],
          ),
        ),
      ),
    );
  }
}

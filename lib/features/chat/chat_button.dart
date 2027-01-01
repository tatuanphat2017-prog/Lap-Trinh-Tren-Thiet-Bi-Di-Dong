import 'package:flutter/material.dart';

import 'chat_screen.dart';
import 'chat_service.dart';

/// Nút mở chat, hiện sẵn tin mới nhất nếu người kia đang chờ trả lời.
class ChatButton extends StatefulWidget {
  const ChatButton({super.key, required this.orderId, required this.isShopper});

  final String orderId;
  final bool isShopper;

  @override
  State<ChatButton> createState() => _ChatButtonState();
}

class _ChatButtonState extends State<ChatButton> {
  late final _last = ChatService.watch(widget.orderId, limit: 1);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _last,
      builder: (context, snapshot) {
        final messages = snapshot.data ?? const <ChatMessage>[];
        final waiting = messages.isNotEmpty && !messages.first.isMine;
        return Card(
          child: ListTile(
            leading: Badge(
              isLabelVisible: waiting,
              child: const Icon(Icons.chat),
            ),
            title: Text(
              widget.isShopper ? 'Nhắn khách' : 'Nhắn người đi chợ',
            ),
            subtitle: messages.isEmpty
                ? null
                : Text(
                    messages.first.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  orderId: widget.orderId,
                  isShopper: widget.isShopper,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../orders/order_service.dart';
import 'chat_service.dart';

/// Khung chat của một đơn, dùng chung cho khách và người đi chợ.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.orderId, required this.isShopper});

  final String orderId;
  final bool isShopper;

  /// Khung chat đang mở, để khỏi báo tin nhắn người dùng đang đọc.
  static String? openOrderId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final _order = OrderService.watch(widget.orderId);
  late final _messages = ChatService.watch(widget.orderId);
  final _input = TextEditingController();

  static const _shopperReplies = [
    'Món này hết hàng, bạn muốn đổi món khác không?',
    'Mình đang mua, bạn đợi chút nhé.',
    'Mình đến nơi rồi.',
  ];

  static const _customerReplies = [
    'Được, đổi giúp mình.',
    'Bỏ món đó đi nhé.',
    'Mình ra lấy ngay.',
  ];

  @override
  void initState() {
    super.initState();
    ChatScreen.openOrderId = widget.orderId;
  }

  @override
  void dispose() {
    ChatScreen.openOrderId = null;
    _input.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final message = text.trim();
    if (message.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ChatService.send(widget.orderId, message);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Không gửi được tin nhắn. Thử lại.')),
      );
    }
  }

  void _sendTyped() {
    final text = _input.text;
    _input.clear();
    _send(text);
  }

  Widget _bubble(ChatMessage message) {
    final colors = Theme.of(context).colorScheme;
    final time = message.sentAt;
    final clock = '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: message.isMine
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(message.text),
            Text(clock, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }

  Widget _composer() {
    final replies = widget.isShopper ? _shopperReplies : _customerReplies;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final reply in replies)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(reply),
                      onPressed: () => _send(reply),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLength: 500,
                  minLines: 1,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Nhập tin nhắn',
                    counterText: '',
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Gửi',
                icon: const Icon(Icons.send),
                onPressed: _sendTyped,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isShopper ? 'Nhắn khách' : 'Nhắn người đi chợ'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder(
                stream: _messages,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Không tải được tin nhắn.'));
                  }
                  final messages = snapshot.data;
                  if (messages == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (messages.isEmpty) {
                    return const Center(child: Text('Chưa có tin nhắn nào'));
                  }
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => _bubble(messages[i]),
                  );
                },
              ),
            ),
            StreamBuilder<GroceryOrder?>(
              stream: _order,
              builder: (context, snapshot) {
                final order = snapshot.data;
                if (order == null) return const SizedBox.shrink();
                if (!ChatService.canSend(order.status)) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Đơn đã kết thúc, chỉ xem lại được tin nhắn.'),
                  );
                }
                return _composer();
              },
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../models/order.dart';
import '../chat/chat_screen.dart';
import '../chat/chat_service.dart';
import '../orders/order_format.dart';
import 'notification_service.dart';

/// Nghe Firestore suốt thời gian đăng nhập và báo khi có đơn mới, đơn đổi
/// trạng thái hoặc có tin nhắn đến.
class AppNotifier extends StatefulWidget {
  const AppNotifier({super.key, required this.user, required this.child});

  final AppUser user;
  final Widget child;

  @override
  State<AppNotifier> createState() => _AppNotifierState();
}

class _AppNotifierState extends State<AppNotifier> {
  final _subscriptions = <StreamSubscription<Object?>>[];
  final _chats = <String, StreamSubscription<List<ChatMessage>>>{};
  final _statuses = <String, OrderStatus>{};
  final _knownPending = <String>{};
  bool _firstPending = true;

  bool get _isShopper => widget.user.role == UserRole.shopper;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await NotificationService.init();
    if (!mounted) return;
    final orders = FirebaseFirestore.instance.collection('orders');
    final mine = orders.where(
      _isShopper ? 'shopperId' : 'customerId',
      isEqualTo: widget.user.id,
    );
    _listen(mine, _onMyOrders);
    if (_isShopper) {
      _listen(
        orders.where('status', isEqualTo: OrderStatus.pending.name),
        _onPending,
      );
    }
  }

  void _listen(
    Query<Map<String, dynamic>> query,
    void Function(List<GroceryOrder>) onData,
  ) {
    _subscriptions.add(
      query
          .snapshots(includeMetadataChanges: true)
          // Bỏ dữ liệu lưu tạm để không báo nhầm đơn cũ.
          .where((s) => !s.metadata.isFromCache)
          .listen(
            (s) => onData([
              for (final d in s.docs) GroceryOrder.fromMap(d.id, d.data()),
            ]),
            onError: (_) {},
          ),
    );
  }

  void _onPending(List<GroceryOrder> orders) {
    final fresh =
        orders.where((o) => !_knownPending.contains(o.id)).toList();
    _knownPending.addAll(fresh.map((o) => o.id));
    if (_firstPending) {
      _firstPending = false;
      if (orders.isNotEmpty) {
        NotificationService.show(
          'Đơn đang chờ',
          'Có ${orders.length} đơn chưa ai nhận.',
        );
      }
      return;
    }
    for (final order in fresh) {
      NotificationService.show(
        'Có đơn mới',
        '${order.items.length} món · ${money(order.payable)} · ${order.address}',
      );
    }
  }

  void _onMyOrders(List<GroceryOrder> orders) {
    for (final order in orders) {
      final before = _statuses[order.id];
      _statuses[order.id] = order.status;
      // Khách được báo khi trạng thái đổi. Đơn do chính khách hủy thì thôi.
      final selfCancelled = order.status == OrderStatus.cancelled &&
          order.cancelReason.isEmpty;
      if (!_isShopper &&
          before != null &&
          before != order.status &&
          !selfCancelled) {
        NotificationService.show(
          statusText(order.status),
          order.status == OrderStatus.cancelled
              ? 'Người đi chợ hủy đơn: ${order.cancelReason}'
              : 'Đơn ${order.items.length} món · ${money(order.payable)}',
        );
      }
      _watchChat(order);
    }
  }

  void _watchChat(GroceryOrder order) {
    if (!ChatService.canSend(order.status)) {
      _chats.remove(order.id)?.cancel();
      return;
    }
    if (_chats.containsKey(order.id)) return;
    String? last;
    _chats[order.id] = ChatService.watch(order.id, limit: 1).listen(
      (messages) {
        if (messages.isEmpty) return;
        final message = messages.first;
        final key = '${message.senderId}|${message.text}';
        if (key == last) return;
        last = key;
        // Đang mở đúng khung chat thì không cần báo.
        if (message.isMine || ChatScreen.openOrderId == order.id) return;
        NotificationService.show(
          _isShopper ? 'Khách nhắn tin' : 'Người đi chợ nhắn tin',
          message.text,
        );
      },
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    for (final chat in _chats.values) {
      chat.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

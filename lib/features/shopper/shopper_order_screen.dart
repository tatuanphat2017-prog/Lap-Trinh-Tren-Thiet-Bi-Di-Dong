import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/order.dart';
import '../chat/chat_button.dart';
import '../orders/order_format.dart';
import '../orders/order_service.dart';
import '../orders/status_stepper.dart';
import 'fake_map.dart';
import 'shopper_service.dart';

/// Người đi chợ xử lý một đơn đã nhận: tick món, chuyển trạng thái, hoàn thành.
class ShopperOrderScreen extends StatefulWidget {
  const ShopperOrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<ShopperOrderScreen> createState() => _ShopperOrderScreenState();
}

class _ShopperOrderScreenState extends State<ShopperOrderScreen> {
  late final _order = OrderService.watch(widget.orderId);
  bool _busy = false;

  static const _steps = [
    OrderStatus.accepted,
    OrderStatus.shopping,
    OrderStatus.delivering,
    OrderStatus.done,
  ];

  Future<void> _run(Future<void> Function() task) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await task();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Không cập nhật được, thử lại sau.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _next(GroceryOrder order) async {
    final next = ShopperService.nextStatus(order.status);
    if (next == null) return;

    if (next == OrderStatus.delivering) {
      final missing = order.items.where((e) => !e.bought).length;
      if (missing > 0) {
        final ok = await _confirm(
          'Còn $missing món chưa tick',
          'Bạn vẫn muốn đi giao chứ?',
          'Đi giao',
        );
        if (ok != true) return;
      }
    }

    if (next == OrderStatus.done) {
      final km = kmOf(order);
      final ok = await _confirm(
        'Hoàn thành đơn?',
        'Nhớ thu của khách ${money(order.payable)} (COD).\n\n'
            'Quãng đường: ${km.toStringAsFixed(1)} km\n'
            'Thu nhập: ${money(feeOf(order))}',
        'Hoàn thành',
      );
      if (ok != true) return;
      await _run(() => ShopperService.complete(order));
      return;
    }

    await _run(() => ShopperService.setStatus(order.id, next));
  }

  static const _cancelReasons = [
    'Không liên lạc được với khách',
    'Chợ hết hàng',
    'Tôi có việc đột xuất',
  ];

  /// Bắt chọn lý do để khách biết vì sao đơn bị hủy.
  Future<void> _cancel(GroceryOrder order) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Vì sao bạn hủy đơn?'),
        children: [
          for (final reason in _cancelReasons)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, reason),
              child: Text(reason),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Không hủy nữa',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
    if (reason == null) return;
    await _run(() async {
      await ShopperService.cancel(order.id, reason);
      messenger.showSnackBar(const SnackBar(content: Text('Đã hủy đơn.')));
      navigator.pop();
    });
  }

  Future<bool?> _confirm(String title, String body, String yes) =>
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Không'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(yes),
            ),
          ],
        ),
      );

  String? _actionLabel(OrderStatus s) => switch (s) {
        OrderStatus.accepted => 'Bắt đầu đi mua',
        OrderStatus.shopping => 'Đã mua xong, đi giao',
        OrderStatus.delivering => 'Đã giao, hoàn thành',
        _ => null,
      };

  IconData _actionIcon(OrderStatus s) => switch (s) {
        OrderStatus.accepted => Icons.storefront,
        OrderStatus.shopping => Icons.delivery_dining,
        _ => Icons.check_circle,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xử lý đơn')),
      body: StreamBuilder(
        stream: _order,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Không tải được đơn.'));
          }
          final order = snapshot.data;
          if (order == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _body(context, order);
        },
      ),
    );
  }

  Widget _body(BuildContext context, GroceryOrder order) {
    final theme = Theme.of(context);
    final bought = order.items.where((e) => e.bought).length;
    final canTick = order.status == OrderStatus.shopping;
    final label = _actionLabel(order.status);
    final cancelled = order.status == OrderStatus.cancelled;
    // Đơn người khác nhận hoặc khách tự hủy thì không có khung chat của mình.
    final isMine = order.shopperId == FirebaseAuth.instance.currentUser?.uid;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              if (order.status == OrderStatus.cancelled)
                ListTile(
                  leading: const Icon(Icons.cancel, color: Colors.grey),
                  title: const Text('Đơn đã hủy'),
                  subtitle: order.cancelReason.isEmpty
                      ? null
                      : Text(order.cancelReason),
                ),
              // Thanh tiến trình
              if (!cancelled) Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: StatusStepper(steps: _steps, current: order.status),
              ),
              const Divider(),
              // Bản đồ giả và thu nhập dự kiến
              if (!cancelled) Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: FakeRouteMap(orderId: order.id, distanceKm: kmOf(order)),
              ),
              if (!cancelled) ListTile(
                leading: const Icon(Icons.payments, color: Colors.green),
                title: Text(order.status == OrderStatus.done
                    ? 'Đã nhận'
                    : 'Thu nhập dự kiến'),
                subtitle: Text('${kmOf(order).toStringAsFixed(1)} km'),
                trailing: Text(
                  '+${money(feeOf(order))}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
              // Nhắn tin, ví dụ khi hết món cần hỏi khách.
              if (isMine) Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ChatButton(orderId: order.id, isShopper: true),
              ),
              // Khách hàng
              ListTile(
                leading: const Icon(Icons.place),
                title: Text(order.address),
                subtitle: const Text('Địa chỉ giao'),
              ),
              if (order.phone.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: Text(order.phone),
                  subtitle: const Text('Số điện thoại khách'),
                  trailing: IconButton(
                    tooltip: 'Sao chép',
                    icon: const Icon(Icons.copy),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: order.phone));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã sao chép số điện thoại')),
                      );
                    },
                  ),
                ),
              if (order.note.isNotEmpty)
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  color: Colors.amber.shade50,
                  child: ListTile(
                    leading: const Icon(Icons.sticky_note_2, color: Colors.amber),
                    title: Text(order.note),
                    subtitle: const Text('Lời dặn của khách'),
                  ),
                ),
              const Divider(),
              // Danh sách món
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Row(
                  children: [
                    Text('Danh sách món', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Text('Đã mua $bought/${order.items.length}'),
                  ],
                ),
              ),
              if (!canTick && order.status == OrderStatus.accepted)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Bấm "Bắt đầu đi mua" để tick món.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              for (var i = 0; i < order.items.length; i++)
                CheckboxListTile(
                  value: order.items[i].bought,
                  onChanged: canTick && !_busy
                      ? (_) => _run(() => ShopperService.toggleItem(order, i))
                      : null,
                  title: Text(
                    order.items[i].name,
                    style: order.items[i].bought
                        ? const TextStyle(decoration: TextDecoration.lineThrough)
                        : null,
                  ),
                  subtitle: Text(
                    '${order.items[i].quantity} ${order.items[i].unit} · '
                    '${money(order.items[i].price)}/${order.items[i].unit}',
                  ),
                  secondary: Text(
                    money((order.items[i].price * order.items[i].quantity).round()),
                  ),
                ),
              ListTile(
                title: const Text('Tiền hàng'),
                trailing: Text(money(order.total)),
              ),
              ListTile(
                title: const Text('Phí giao hàng'),
                trailing: Text(money(order.shipFee ?? 0)),
              ),
              ListTile(
                title: Text(cancelled ? 'Tổng đơn' : 'Thu của khách (COD)'),
                trailing: Text(
                  money(order.payable),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (order.status == OrderStatus.done && order.rating != null)
                ListTile(
                  leading: const Icon(Icons.star, color: Colors.amber),
                  title: Text('Khách đánh giá ${order.rating}/5'),
                  subtitle: order.review.isEmpty ? null : Text(order.review),
                ),
            ],
          ),
        ),
        if (label != null)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : () => _next(order),
                      icon: _busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(_actionIcon(order.status)),
                      label: Text(label),
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => _cancel(order),
                    child: const Text(
                      'Hủy đơn',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

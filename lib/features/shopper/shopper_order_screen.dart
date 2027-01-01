import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/order.dart';
import '../orders/order_format.dart';
import '../orders/order_service.dart';
import 'fake_map.dart';
import 'shopper_service.dart';
import 'shopper_widgets.dart';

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
        'Nhớ thu của khách ${money(order.total)} (COD).\n\n'
            'Quãng đường: ${km.toStringAsFixed(1)} km\n'
            'Thu nhập: ${money(shippingFee(km))}',
        'Hoàn thành',
      );
      if (ok != true) return;
      await _run(() => ShopperService.complete(order));
      return;
    }

    await _run(() => ShopperService.setStatus(order.id, next));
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
    final reached = _steps.indexOf(order.status);
    final label = _actionLabel(order.status);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              // Thanh tiến trình
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    for (var i = 0; i < _steps.length; i++) ...[
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: i <= reached
                                  ? statusColor(_steps[i])
                                  : Colors.grey.shade300,
                              child: Icon(
                                i < reached ? Icons.check : Icons.circle,
                                size: i < reached ? 16 : 8,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              statusText(_steps[i]),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(),
              // Bản đồ giả và thu nhập dự kiến
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: FakeRouteMap(orderId: order.id, distanceKm: kmOf(order)),
              ),
              ListTile(
                leading: const Icon(Icons.payments, color: Colors.green),
                title: Text(order.status == OrderStatus.done
                    ? 'Đã nhận'
                    : 'Thu nhập dự kiến'),
                subtitle: Text('${kmOf(order).toStringAsFixed(1)} km'),
                trailing: Text(
                  '+${money(shippingFee(kmOf(order)))}',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(color: Colors.green, fontWeight: FontWeight.bold),
                ),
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
                title: const Text('Tiền hàng thu của khách (COD)'),
                trailing: Text(
                  money(order.total),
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
              padding: const EdgeInsets.all(16),
              child: SizedBox(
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
            ),
          ),
      ],
    );
  }
}

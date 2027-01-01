import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../chat/chat_button.dart';
import 'checkout_screen.dart';
import 'order_format.dart';
import 'order_service.dart';
import 'rating_section.dart';
import 'status_stepper.dart';

/// Theo dõi một đơn, tự cập nhật khi người đi chợ đổi trạng thái.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late final _order = OrderService.watch(widget.orderId);

  static const _steps = [
    OrderStatus.pending,
    OrderStatus.accepted,
    OrderStatus.shopping,
    OrderStatus.delivering,
    OrderStatus.done,
  ];

  Future<void> _cancel() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy đơn này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy đơn'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await OrderService.cancel(widget.orderId);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Không hủy được. Đơn có thể đã được nhận.')),
      );
    }
  }

  Future<void> _reorder(GroceryOrder order) async {
    final navigator = Navigator.of(context);
    final placed = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          items: [
            for (final item in order.items)
              OrderItem(
                productId: item.productId,
                name: item.name,
                price: item.price,
                unit: item.unit,
                quantity: item.quantity,
              ),
          ],
          initialAddress: order.address,
          initialNote: order.note,
        ),
      ),
    );
    // Đặt xong thì về danh sách để thấy đơn mới.
    if (placed == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn')),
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
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (order.status == OrderStatus.cancelled)
                ListTile(
                  leading: const Icon(Icons.cancel),
                  title: const Text('Đơn đã hủy'),
                  subtitle: order.cancelReason.isEmpty
                      ? null
                      : Text('Người đi chợ hủy: ${order.cancelReason}'),
                )
              else
                StatusStepper(steps: _steps, current: order.status),
              if (order.shopperId != null)
                ChatButton(orderId: order.id, isShopper: false),
              const Divider(),
              for (final item in order.items)
                ListTile(
                  title: Text(item.name),
                  subtitle: Text('${item.quantity} ${item.unit}'),
                  trailing: Text(money((item.price * item.quantity).round())),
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
                title: const Text('Tổng cộng (COD)'),
                trailing: Text(money(order.payable)),
              ),
              ListTile(
                leading: const Icon(Icons.place),
                title: Text(order.address),
                subtitle: Text(order.phone),
              ),
              if (order.note.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.notes),
                  title: Text(order.note),
                  subtitle: const Text('Ghi chú'),
                ),
              if (order.status == OrderStatus.done)
                RatingSection(order: order),
              if (order.status == OrderStatus.done ||
                  order.status == OrderStatus.cancelled)
                FilledButton.icon(
                  onPressed: () => _reorder(order),
                  icon: const Icon(Icons.replay),
                  label: const Text('Đặt lại đơn này'),
                ),
              if (order.status == OrderStatus.pending)
                OutlinedButton(
                  onPressed: _cancel,
                  child: const Text('Hủy đơn'),
                ),
            ],
          );
        },
      ),
    );
  }
}

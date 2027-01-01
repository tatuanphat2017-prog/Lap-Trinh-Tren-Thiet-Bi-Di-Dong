import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../orders/order_format.dart';
import 'shopper_service.dart';

/// Màu cho từng trạng thái, dùng chung cho các màn người đi chợ.
Color statusColor(OrderStatus s) => switch (s) {
      OrderStatus.pending => Colors.orange,
      OrderStatus.accepted => Colors.blue,
      OrderStatus.shopping => Colors.purple,
      OrderStatus.delivering => Colors.teal,
      OrderStatus.done => Colors.green,
      OrderStatus.cancelled => Colors.grey,
    };

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        statusText(status),
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}

/// Thẻ tóm tắt một đơn: số món, tiền hàng, địa chỉ, giờ đặt.
class ShopperOrderCard extends StatelessWidget {
  const ShopperOrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.action,
    this.trailing,
  });

  final GroceryOrder order;
  final VoidCallback? onTap;

  /// Nút ở cuối thẻ, ví dụ "Nhận đơn".
  final Widget? action;

  /// Góc phải tiêu đề, mặc định là chip trạng thái.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bought = order.items.where((e) => e.bought).length;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.shopping_basket, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${order.items.length} món · ${money(order.total)}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  trailing ?? StatusChip(order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.items.map((e) => e.name).join(', '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              _Line(icon: Icons.place, text: order.address),
              _Line(icon: Icons.schedule, text: dateText(order.createdAt)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.route, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text('${kmOf(order).toStringAsFixed(1)} km'),
                  const Spacer(),
                  Text(
                    '+${money(shippingFee(kmOf(order)))}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (order.status == OrderStatus.shopping)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: LinearProgressIndicator(
                    value: order.items.isEmpty ? 0 : bought / order.items.length,
                  ),
                ),
              if (action != null) ...[
                const SizedBox(height: 10),
                SizedBox(width: double.infinity, child: action),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey),
            const SizedBox(width: 6),
            Expanded(
              child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      );
}

/// Màn trống có biểu tượng và lời nhắn.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(text, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      );
}

import 'package:flutter/material.dart';

import '../../models/order.dart';
import 'checkout_screen.dart';
import 'order_detail_screen.dart';
import 'order_format.dart';
import 'order_service.dart';

/// Lịch sử đơn của Khách.
class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final _orders = OrderService.myOrders();

  // TẠM: để thử đặt đơn khi chưa có giỏ hàng. Xóa khi giỏ hàng đã nối vào
  // CheckoutScreen.
  static const _sampleItems = [
    OrderItem(
      productId: 'mau-1',
      name: 'Rau muống',
      price: 10000,
      unit: 'bó',
      quantity: 2,
    ),
    OrderItem(
      productId: 'mau-2',
      name: 'Thịt heo ba rọi',
      price: 140000,
      unit: 'kg',
      quantity: 0.5,
    ),
  ];

  static const _tabs = ['Đang xử lý', 'Đang giao', 'Đã giao', 'Đã hủy'];

  static int _tabOf(OrderStatus status) => switch (status) {
        OrderStatus.delivering => 1,
        OrderStatus.done => 2,
        OrderStatus.cancelled => 3,
        _ => 0,
      };

  Widget _list(List<GroceryOrder> orders) {
    if (orders.isEmpty) {
      return const Center(child: Text('Chưa có đơn nào'));
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final order = orders[i];
        final stars = order.rating == null ? '' : ' · ${order.rating}★';
        return ListTile(
          title: Text('${order.items.length} món · ${money(order.payable)}'),
          subtitle: Text('${dateText(order.createdAt)}$stars'),
          trailing: Text(statusText(order.status)),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: order.id),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Đơn của tôi'),
          bottom: TabBar(tabs: [for (final t in _tabs) Tab(text: t)]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CheckoutScreen(items: _sampleItems),
            ),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Tạo đơn thử'),
        ),
        body: StreamBuilder(
          stream: _orders,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(child: Text('Không tải được danh sách đơn.'));
            }
            final orders = snapshot.data;
            if (orders == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                for (var tab = 0; tab < _tabs.length; tab++)
                  _list(
                    orders.where((o) => _tabOf(o.status) == tab).toList(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

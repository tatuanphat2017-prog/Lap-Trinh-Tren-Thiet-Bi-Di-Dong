import 'package:flutter/material.dart';

/// Bảo phụ trách: đặt đơn, lịch sử đơn, theo dõi trạng thái.
class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng (Bảo)')),
      body: const Center(child: Text('Chưa có đơn nào')),
    );
  }
}

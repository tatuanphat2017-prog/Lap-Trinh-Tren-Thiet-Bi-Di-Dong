import 'package:flutter/material.dart';

import '../orders/order_list_screen.dart';

/// Lãng phụ trách: danh mục, sản phẩm, tìm kiếm, giỏ hàng.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sản phẩm (Lãng)')),
      body: Center(
        child: FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrderListScreen()),
          ),
          child: const Text('Đơn của tôi'),
        ),
      ),
    );
  }
}

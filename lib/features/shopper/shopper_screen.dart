import 'package:flutter/material.dart';

/// Huy phụ trách: nhận đơn, tick món đã mua, cập nhật trạng thái, thu nhập.
class ShopperScreen extends StatelessWidget {
  const ShopperScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Người đi chợ (Huy)')),
      body: const Center(child: Text('Chưa có đơn mới')),
    );
  }
}

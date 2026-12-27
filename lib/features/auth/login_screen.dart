import 'package:flutter/material.dart';

import '../products/home_screen.dart';
import '../shopper/shopper_screen.dart';

/// Phát phụ trách. Màn hình tạm, thay bằng đăng nhập thật.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập (Phát)')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => _open(context, const HomeScreen()),
              child: const Text('Vào vai Khách'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _open(context, const ShopperScreen()),
              child: const Text('Vào vai Người đi chợ'),
            ),
          ],
        ),
      ),
    );
  }
}

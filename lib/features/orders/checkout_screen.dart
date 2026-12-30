import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/order.dart';
import 'order_format.dart';
import 'order_service.dart';

/// Xác nhận đơn. Giỏ hàng mở màn hình này bằng danh sách món đã chọn.
/// Đặt xong thì màn hình đóng và trả về `true`.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.items,
    this.initialAddress = '',
    this.initialNote = '',
  });

  final List<OrderItem> items;

  /// Điền sẵn khi đặt lại đơn cũ.
  final String initialAddress;
  final String initialNote;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final _address = TextEditingController(text: widget.initialAddress);
  late final _note = TextEditingController(text: widget.initialNote);
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _fillFromProfile();
  }

  /// Điền sẵn số điện thoại và địa chỉ mặc định từ hồ sơ.
  Future<void> _fillFromProfile() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (!mounted) return;
      // Không ghi đè những gì đã có hoặc khách đang gõ.
      if (_phone.text.isEmpty) {
        _phone.text = doc.data()?['phone'] as String? ?? '';
      }
      if (_address.text.isEmpty) {
        _address.text = doc.data()?['address'] as String? ?? '';
      }
    } catch (_) {
      // Không lấy được thì khách tự nhập.
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await OrderService.placeOrder(
        items: widget.items,
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        note: _note.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đặt đơn không thành công. Thử lại.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận đơn')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in widget.items)
                ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.quantity} ${item.unit} x ${money(item.price)}',
                  ),
                  trailing: Text(money((item.price * item.quantity).round())),
                ),
              const Divider(),
              ListTile(
                title: const Text('Tổng cộng'),
                subtitle: const Text('Thanh toán khi nhận hàng (COD)'),
                trailing: Text(
                  money(OrderService.totalOf(widget.items)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextFormField(
                controller: _address,
                decoration:
                    const InputDecoration(labelText: 'Địa chỉ giao hàng'),
                validator: (v) => (v?.trim().length ?? 0) < 5
                    ? 'Nhập địa chỉ đầy đủ'
                    : null,
              ),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                validator: (v) => RegExp(r'^0\d{9}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Số điện thoại gồm 10 số, bắt đầu bằng 0',
              ),
              TextFormField(
                controller: _note,
                maxLength: 200,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú cho người đi chợ',
                  hintText: 'Ví dụ: chọn rau non',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy || widget.items.isEmpty ? null : _submit,
                child: Text(_busy ? 'Đang đặt...' : 'Đặt đơn'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.updateProfile(
        widget.user.id,
        _name.text.trim(),
        _phone.text.trim(),
      );
      if (mounted) showMessage(context, 'Đã lưu hồ sơ.');
    } catch (e) {
      if (mounted) showMessage(context, AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isShopper = widget.user.role == UserRole.shopper;
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Vai trò: ${isShopper ? 'Người đi chợ' : 'Khách'}'),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Họ tên'),
              validator: requiredField,
            ),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Số điện thoại'),
              validator: phoneField,
            ),
            const SizedBox(height: 24),
            BusyButton(busy: _busy, label: 'Lưu', onPressed: _save),
            TextButton(
              onPressed: AuthService.signOut,
              child: const Text('Đăng xuất'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';

/// Dùng khi tài khoản đã tạo nhưng chưa lưu được hồ sơ.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, required this.uid});

  final String uid;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  UserRole _role = UserRole.customer;
  Gender _gender = Gender.male;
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
      await AuthService.createProfile(
        AppUser(
          id: widget.uid,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          role: _role,
          gender: _gender,
        ),
      );
    } catch (e) {
      if (mounted) showMessage(context, AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bổ sung hồ sơ')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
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
            const SizedBox(height: 16),
            GenderPicker(
              value: _gender,
              onChanged: (g) => setState(() => _gender = g),
            ),
            const SizedBox(height: 12),
            RolePicker(
              value: _role,
              onChanged: (role) => setState(() => _role = role),
            ),
            const SizedBox(height: 24),
            BusyButton(busy: _busy, label: 'Lưu', onPressed: _save),
            const TextButton(
              onPressed: AuthService.signOut,
              child: Text('Đăng xuất'),
            ),
          ],
        ),
      ),
    );
  }
}

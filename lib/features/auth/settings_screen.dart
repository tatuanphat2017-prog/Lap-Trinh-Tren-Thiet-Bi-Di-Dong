import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'auth_service.dart';
import 'auth_widgets.dart';
import 'change_credential_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _address = TextEditingController(text: widget.user.address);
  late Gender _gender = widget.user.gender;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await AuthService.updateProfile(
        widget.user.id,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        gender: _gender,
        address: _address.text.trim(),
      );
      if (mounted) showMessage(context, 'Đã lưu thông tin.');
    } catch (e) {
      if (mounted) showMessage(context, AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openChange(Credential type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChangeCredentialScreen(type: type)),
    );
  }

  Future<void> _signOut() async {
    // Đóng màn cài đặt trước để lộ màn đăng nhập.
    Navigator.popUntil(context, (route) => route.isFirst);
    await AuthService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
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
              TextFormField(
                controller: _address,
                maxLines: 2,
                minLines: 1,
                decoration: const InputDecoration(
                  labelText: 'Địa chỉ mặc định',
                  hintText: 'Số nhà, đường, phường, quận',
                ),
                // Được để trống, nhưng đã nhập thì phải đủ.
                validator: (v) {
                  final length = v?.trim().length ?? 0;
                  return length > 0 && length < 5
                      ? 'Nhập địa chỉ đầy đủ'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              GenderPicker(
                value: _gender,
                onChanged: (g) => setState(() => _gender = g),
              ),
              const SizedBox(height: 16),
              BusyButton(busy: _busy, label: 'Lưu', onPressed: _save),
              const Divider(height: 32),
              ListTile(
                leading: const Icon(Icons.lock),
                title: const Text('Đổi mật khẩu'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openChange(Credential.password),
              ),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Đổi email'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openChange(Credential.email),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Đăng xuất'),
                onTap: _signOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

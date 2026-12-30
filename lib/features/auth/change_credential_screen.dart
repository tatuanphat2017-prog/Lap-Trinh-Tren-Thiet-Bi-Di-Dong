import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'auth_widgets.dart';

enum Credential { password, email }

/// Đổi mật khẩu hoặc email. Cả hai đều phải nhập mật khẩu hiện tại.
class ChangeCredentialScreen extends StatefulWidget {
  const ChangeCredentialScreen({super.key, required this.type});

  final Credential type;

  @override
  State<ChangeCredentialScreen> createState() => _ChangeCredentialScreenState();
}

class _ChangeCredentialScreenState extends State<ChangeCredentialScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;

  bool get _isPassword => widget.type == Credential.password;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      if (_isPassword) {
        await AuthService.changePassword(_current.text, _next.text);
      } else {
        await AuthService.changeEmail(_current.text, _next.text.trim());
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isPassword
                ? 'Đã đổi mật khẩu.'
                : 'Đã gửi thư xác nhận đến email mới. Bấm link trong thư '
                    'rồi đăng nhập lại.',
          ),
        ),
      );
      navigator.pop();
    } catch (e) {
      final wrong = e is FirebaseAuthException &&
          (e.code == 'invalid-credential' || e.code == 'wrong-password');
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            wrong ? 'Mật khẩu hiện tại không đúng.' : AuthService.messageFor(e),
          ),
        ),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isPassword ? 'Đổi mật khẩu' : 'Đổi email';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextFormField(
                controller: _current,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Mật khẩu hiện tại'),
                validator: requiredField,
              ),
              TextFormField(
                controller: _next,
                obscureText: _isPassword,
                keyboardType:
                    _isPassword ? null : TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: _isPassword ? 'Mật khẩu mới' : 'Email mới',
                ),
                validator: _isPassword
                    ? (v) => (v?.length ?? 0) < 6 ? 'Ít nhất 6 ký tự' : null
                    : requiredField,
              ),
              if (_isPassword)
                TextFormField(
                  controller: _repeat,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Nhập lại mật khẩu mới',
                  ),
                  validator: (v) =>
                      v == _next.text ? null : 'Mật khẩu nhập lại không khớp',
                ),
              const SizedBox(height: 24),
              BusyButton(busy: _busy, label: title, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

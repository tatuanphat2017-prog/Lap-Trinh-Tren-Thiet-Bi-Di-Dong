import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import 'auth_service.dart';
import 'settings_screen.dart';

/// Chỉ để xem thông tin. Muốn sửa thì bấm bánh răng.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await AuthService.reload();
      if (mounted) setState(() {});
    } catch (_) {
      // Mất mạng thì dùng email đang có.
    }
  }

  Widget _info(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon),
        title: Text(value),
        subtitle: Text(label),
      );

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final female = user.gender == Gender.female;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
        actions: [
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen(user: user)),
              );
              await _refresh();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor:
                female ? Colors.pink.shade100 : Colors.blue.shade100,
            child: Icon(
              female ? Icons.woman : Icons.man,
              size: 72,
              color: female ? Colors.pink.shade700 : Colors.blue.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _info(Icons.phone, 'Số điện thoại', user.phone),
          _info(Icons.email, 'Email', AuthService.email),
          _info(
            Icons.home,
            'Địa chỉ mặc định',
            user.address.isEmpty ? 'Chưa có' : user.address,
          ),
          _info(Icons.wc, 'Giới tính', female ? 'Nữ' : 'Nam'),
          _info(
            Icons.badge,
            'Vai trò',
            user.role == UserRole.shopper ? 'Người đi chợ' : 'Khách',
          ),
        ],
      ),
    );
  }
}

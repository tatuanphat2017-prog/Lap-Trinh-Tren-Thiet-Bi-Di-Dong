import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../notifications/app_notifier.dart';
import '../products/home_screen.dart';
import '../shopper/shopper_screen.dart';
import 'auth_service.dart';
import 'complete_profile_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

/// Chọn màn hình theo trạng thái đăng nhập và vai trò.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _auth = AuthService.authChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _auth,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = snapshot.data;
        if (user == null) return const LoginScreen();
        return _ProfileGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

class _ProfileGate extends StatefulWidget {
  const _ProfileGate({super.key, required this.uid});

  final String uid;

  @override
  State<_ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<_ProfileGate> {
  late final _profile = AuthService.profileChanges(widget.uid);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _profile,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(AuthService.messageFor(snapshot.error!)),
                  const TextButton(
                    onPressed: AuthService.signOut,
                    child: Text('Đăng xuất'),
                  ),
                ],
              ),
            ),
          );
        }
        final doc = snapshot.data;
        final data = doc?.data();
        if (data != null) {
          final user = AppUser.fromMap(widget.uid, data);
          return AppNotifier(user: user, child: _RoleShell(user: user));
        }
        // Chưa có câu trả lời từ máy chủ thì chưa kết luận là thiếu hồ sơ.
        if (doc == null || doc.metadata.isFromCache) return const _Loading();
        return CompleteProfileScreen(uid: widget.uid);
      },
    );
  }
}

class _RoleShell extends StatefulWidget {
  const _RoleShell({required this.user});

  final AppUser user;

  @override
  State<_RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<_RoleShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final home = widget.user.role == UserRole.shopper
        ? const ShopperScreen()
        : const HomeScreen();
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [home, ProfileScreen(user: widget.user)],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Trang chủ'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Hồ sơ'),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

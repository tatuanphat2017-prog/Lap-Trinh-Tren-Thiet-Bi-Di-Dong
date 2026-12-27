/// Vai trò của người dùng.
enum UserRole { customer, shopper }

/// Một tài khoản, lưu ở collection `users`.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
  });

  final String id;
  final String name;
  final String phone;
  final UserRole role;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
        id: id,
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        role: UserRole.values.byName(map['role'] as String? ?? 'customer'),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'role': role.name,
      };
}

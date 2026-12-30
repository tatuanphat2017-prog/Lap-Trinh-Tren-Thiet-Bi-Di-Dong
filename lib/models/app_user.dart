/// Vai trò của người dùng.
enum UserRole { customer, shopper }

enum Gender { male, female }

/// Một tài khoản, lưu ở collection `users`.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.gender = Gender.male,
    this.address = '',
  });

  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final Gender gender;

  /// Địa chỉ hay đặt hàng, tự điền khi đặt đơn.
  final String address;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
        id: id,
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        role: UserRole.values.byName(map['role'] as String? ?? 'customer'),
        gender: Gender.values.byName(map['gender'] as String? ?? 'male'),
        address: map['address'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'role': role.name,
        'gender': gender.name,
        'address': address,
      };
}

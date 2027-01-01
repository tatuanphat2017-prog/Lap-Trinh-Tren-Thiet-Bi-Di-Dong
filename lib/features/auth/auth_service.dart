import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/app_user.dart';

/// Mọi thao tác tài khoản đi qua đây.
class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;
  static final _users = FirebaseFirestore.instance.collection('users');

  static Stream<User?> get authChanges => _auth.authStateChanges();

  static Stream<DocumentSnapshot<Map<String, dynamic>>> profileChanges(
          String uid) =>
      _users.doc(uid).snapshots();

  static Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<void> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required UserRole role,
    required Gender gender,
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await createProfile(
      AppUser(
        id: result.user!.uid,
        name: name,
        phone: phone,
        role: role,
        gender: gender,
      ),
    );
  }

  static Future<void> createProfile(AppUser user) =>
      _users.doc(user.id).set(user.toMap());

  static Future<void> updateProfile(
    String uid, {
    required String name,
    required String phone,
    required Gender gender,
    required String address,
  }) =>
      _users.doc(uid).update({
        'name': name,
        'phone': phone,
        'gender': gender.name,
        'address': address,
      });

  static String get email => _auth.currentUser?.email ?? '';

  /// Lấy lại email mới nhất, ví dụ sau khi bấm link xác nhận đổi email.
  static Future<void> reload() async => _auth.currentUser?.reload();

  /// Firebase bắt nhập lại mật khẩu trước khi đổi thông tin đăng nhập.
  static Future<User> _confirmPassword(String password) async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
    return user;
  }

  static Future<void> changePassword(String current, String next) async {
    final user = await _confirmPassword(current);
    await user.updatePassword(next);
  }

  /// Email chỉ đổi sau khi bấm link trong thư gửi đến địa chỉ mới.
  static Future<void> changeEmail(String password, String newEmail) async {
    final user = await _confirmPassword(password);
    await user.verifyBeforeUpdateEmail(newEmail);
  }

  static Future<void> signOut() => _auth.signOut();

  /// Đổi mã lỗi Firebase thành câu tiếng Việt.
  static String messageFor(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Email không đúng định dạng.';
        case 'invalid-credential':
        case 'user-not-found':
        case 'wrong-password':
          return 'Sai email hoặc mật khẩu.';
        case 'email-already-in-use':
          return 'Email này đã được đăng ký.';
        case 'weak-password':
          return 'Mật khẩu quá yếu (ít nhất 6 ký tự).';
        case 'network-request-failed':
        case 'unavailable':
          return 'Không có kết nối mạng.';
        case 'too-many-requests':
          return 'Thử sai nhiều lần quá. Đợi một lát rồi làm lại.';
        case 'requires-recent-login':
          return 'Hãy đăng xuất, đăng nhập lại rồi thử.';
        case 'permission-denied':
          return 'Không có quyền. Kiểm tra lại Security Rules.';
      }
      return 'Có lỗi xảy ra (${error.code}).';
    }
    return 'Có lỗi xảy ra.';
  }
}

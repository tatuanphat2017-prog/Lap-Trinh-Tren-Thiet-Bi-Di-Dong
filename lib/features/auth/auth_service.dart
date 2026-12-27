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
  }) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await createProfile(
      AppUser(id: result.user!.uid, name: name, phone: phone, role: role),
    );
  }

  static Future<void> createProfile(AppUser user) =>
      _users.doc(user.id).set(user.toMap());

  static Future<void> updateProfile(String uid, String name, String phone) =>
      _users.doc(uid).update({'name': name, 'phone': phone});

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
        case 'permission-denied':
          return 'Không có quyền. Kiểm tra lại Security Rules.';
      }
      return 'Có lỗi xảy ra (${error.code}).';
    }
    return 'Có lỗi xảy ra.';
  }
}

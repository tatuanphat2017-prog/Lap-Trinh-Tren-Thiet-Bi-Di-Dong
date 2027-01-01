import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Thông báo hiện trên thanh trạng thái của Android. Chạy trong máy (không
/// dùng máy chủ), nên chỉ báo được khi app đang mở hoặc đang chạy nền.
class NotificationService {
  NotificationService._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _nextId = 0;

  static Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      // Android 13 trở lên phải xin quyền.
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      // Không bật được thông báo thì app vẫn dùng bình thường.
    }
  }

  static Future<void> show(String title, String body) async {
    if (!_ready) return;
    await _plugin.show(
      id: _nextId++,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'orders',
          'Đơn hàng và tin nhắn',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}

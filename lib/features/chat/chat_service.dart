import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/order.dart';

class ChatMessage {
  const ChatMessage({
    required this.senderId,
    required this.text,
    required this.sentAt,
  });

  final String senderId;
  final String text;
  final DateTime sentAt;

  bool get isMine => senderId == FirebaseAuth.instance.currentUser?.uid;

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
        senderId: map['senderId'] as String? ?? '',
        text: map['text'] as String? ?? '',
        // Tin vừa gửi chưa có giờ máy chủ thì lấy tạm giờ máy.
        sentAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

/// Tin nhắn nằm trong orders/{orderId}/messages.
class ChatService {
  ChatService._();

  static CollectionReference<Map<String, dynamic>> _messages(String orderId) =>
      FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .collection('messages');

  /// Chỉ nhắn được khi đã có người nhận và đơn chưa kết thúc.
  static bool canSend(OrderStatus status) => const [
        OrderStatus.accepted,
        OrderStatus.shopping,
        OrderStatus.delivering,
      ].contains(status);

  /// Tin mới nhất đứng đầu.
  static Stream<List<ChatMessage>> watch(String orderId, {int limit = 100}) =>
      _messages(orderId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((s) => s.docs.map((d) => ChatMessage.fromMap(d.data())).toList());

  static Future<void> send(String orderId, String text) =>
      _messages(orderId).add({
        'senderId': FirebaseAuth.instance.currentUser!.uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
}

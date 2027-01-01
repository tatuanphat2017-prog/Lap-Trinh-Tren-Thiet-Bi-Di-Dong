import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/order.dart';

/// Mọi thao tác đơn hàng phía Khách đi qua đây.
class OrderService {
  OrderService._();

  static final _orders = FirebaseFirestore.instance.collection('orders');

  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static int totalOf(List<OrderItem> items) =>
      items.fold(0, (total, item) => total + (item.price * item.quantity).round());

  static Future<void> placeOrder({
    required List<OrderItem> items,
    required String address,
    required String phone,
    String note = '',
    required double distanceKm,
    required int shipFee,
    required DateTime createdAt,
  }) async {
    final doc = _orders.doc();
    final order = GroceryOrder(
      id: doc.id,
      customerId: _uid,
      items: items,
      address: address,
      phone: phone,
      note: note,
      total: totalOf(items),
      distanceKm: distanceKm,
      shipFee: shipFee,
      createdAt: createdAt,
    );
    await doc.set(order.toMap());
  }

  /// Đơn của tôi, mới nhất lên đầu. Sắp xếp trong app để khỏi tạo index.
  static Stream<List<GroceryOrder>> myOrders() => _orders
      .where('customerId', isEqualTo: _uid)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((d) => GroceryOrder.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  static Stream<GroceryOrder?> watch(String id) =>
      _orders.doc(id).snapshots().map((d) {
        final data = d.data();
        return data == null ? null : GroceryOrder.fromMap(d.id, data);
      });

  /// Security Rules chỉ cho đánh giá đơn đã hoàn thành.
  static Future<void> rate(String id, int rating, String review) =>
      _orders.doc(id).update({'rating': rating, 'review': review});

  /// Security Rules chỉ cho hủy khi đơn chưa có người nhận.
  static Future<void> cancel(String id) =>
      _orders.doc(id).update({'status': OrderStatus.cancelled.name});
}

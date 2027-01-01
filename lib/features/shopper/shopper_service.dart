import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/order.dart';
import '../orders/shipping_fee.dart';
import 'fake_map.dart';

/// Mọi thao tác đơn hàng phía Người đi chợ đi qua đây.
class ShopperService {
  ShopperService._();

  static final _db = FirebaseFirestore.instance;
  static final _orders = _db.collection('orders');

  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static List<GroceryOrder> _parse(QuerySnapshot<Map<String, dynamic>> s) =>
      s.docs.map((d) => GroceryOrder.fromMap(d.id, d.data())).toList();

  /// Đơn chưa ai nhận và đơn đã hủy, cũ nhất lên đầu.
  static Stream<List<GroceryOrder>> pendingOrders() => _orders
      .where('status', whereIn: [
        OrderStatus.pending.name,
        OrderStatus.cancelled.name,
      ])
      .snapshots()
      .map((s) => _parse(s)..sort((a, b) => a.createdAt.compareTo(b.createdAt)));

  /// Mọi đơn tôi đã nhận, mới nhất lên đầu. Sắp xếp trong app để khỏi tạo index.
  static Stream<List<GroceryOrder>> myOrders() => _orders
      .where('shopperId', isEqualTo: _uid)
      .snapshots()
      .map((s) => _parse(s)..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  /// Nhận đơn trong transaction để hai người không nhận trùng.
  /// Trả về false nếu đơn đã có người khác nhận hoặc đã bị hủy.
  static Future<bool> accept(String id) => _db.runTransaction((tx) async {
        final ref = _orders.doc(id);
        final snap = await tx.get(ref);
        final data = snap.data();
        if (data == null || data['status'] != OrderStatus.pending.name) {
          return false;
        }
        tx.update(ref, {
          'status': OrderStatus.accepted.name,
          'shopperId': _uid,
        });
        return true;
      });

  /// Đảo trạng thái đã mua của một món.
  static Future<void> toggleItem(GroceryOrder order, int index) {
    final items = [
      for (var i = 0; i < order.items.length; i++)
        i == index ? _withBought(order.items[i], !order.items[i].bought) : order.items[i],
    ];
    return _orders
        .doc(order.id)
        .update({'items': items.map((e) => e.toMap()).toList()});
  }

  static OrderItem _withBought(OrderItem item, bool bought) => OrderItem(
        productId: item.productId,
        name: item.name,
        price: item.price,
        unit: item.unit,
        quantity: item.quantity,
        bought: bought,
      );

  /// Trạng thái kế tiếp trong quy trình của người đi chợ.
  static OrderStatus? nextStatus(OrderStatus s) => switch (s) {
        OrderStatus.accepted => OrderStatus.shopping,
        OrderStatus.shopping => OrderStatus.delivering,
        OrderStatus.delivering => OrderStatus.done,
        _ => null,
      };

  static Future<void> setStatus(String id, OrderStatus status) =>
      _orders.doc(id).update({'status': status.name});

  /// Hủy đơn đã nhận nhưng chưa giao xong. Đơn hủy không tính thu nhập.
  static Future<void> cancel(String id, String reason) => _orders
      .doc(id)
      .update({'status': OrderStatus.cancelled.name, 'cancelReason': reason});

  /// Hoàn thành đơn. Giờ hoàn thành lấy từ máy chủ để tính thu nhập.
  static Future<void> complete(GroceryOrder order) =>
      _orders.doc(order.id).update({
        'status': OrderStatus.done.name,
        'completedAt': FieldValue.serverTimestamp(),
      });
}

/// Số km của đơn. Đơn cũ chưa lưu km thì sinh theo mã đơn.
double kmOf(GroceryOrder order) => order.distanceKm ?? demoDistanceKm(order.id);

/// Thu nhập của một đơn = phí giao khách trả. Đơn cũ chưa có phí thì tính lại.
int feeOf(GroceryOrder order) =>
    order.shipFee ??
    shippingFee(kmOf(order), at: order.createdAt, itemCount: order.items.length);

/// Thu nhập trong ngày: chỉ đơn đã hoàn thành, xét theo ngày hoàn thành.
int incomeOn(DateTime day, Iterable<GroceryOrder> orders) => orders.where((o) {
      if (o.status != OrderStatus.done) return false;
      final done = o.completedAt ?? o.createdAt;
      return done.year == day.year &&
          done.month == day.month &&
          done.day == day.day;
    }).fold(0, (total, o) => total + feeOf(o));

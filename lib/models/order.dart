import 'package:cloud_firestore/cloud_firestore.dart';

/// Trạng thái đơn, đi theo thứ tự từ trên xuống.
enum OrderStatus {
  pending, // Chờ người nhận
  accepted, // Đã nhận đơn
  shopping, // Đang mua
  delivering, // Đang giao
  done, // Hoàn thành
  cancelled, // Đã hủy
}

/// Một món trong đơn.
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.unit,
    required this.quantity,
    this.bought = false,
  });

  final String productId;
  final String name;
  final int price;
  final String unit;
  final num quantity;

  /// Người đi chợ tick khi đã mua được món này.
  final bool bought;

  factory OrderItem.fromMap(Map<String, dynamic> map) => OrderItem(
        productId: map['productId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        price: (map['price'] as num? ?? 0).toInt(),
        unit: map['unit'] as String? ?? '',
        quantity: map['quantity'] as num? ?? 0,
        bought: map['bought'] as bool? ?? false,
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'price': price,
        'unit': unit,
        'quantity': quantity,
        'bought': bought,
      };
}

/// Một đơn đi chợ, lưu ở collection `orders`.
class GroceryOrder {
  const GroceryOrder({
    required this.id,
    required this.customerId,
    required this.items,
    required this.address,
    this.phone = '',
    this.note = '',
    this.rating,
    this.review = '',
    required this.total,
    required this.createdAt,
    this.shopperId,
    this.distanceKm,
    this.shipFee,
    this.completedAt,
    this.cancelReason = '',
    this.status = OrderStatus.pending,
  });

  final String id;
  final String customerId;

  /// Để trống cho đến khi có người nhận đơn.
  final String? shopperId;
  final List<OrderItem> items;
  final String address;
  final String phone;

  /// Lời dặn cho người đi chợ.
  final String note;

  /// 1 đến 5 sao, để trống khi khách chưa đánh giá.
  final int? rating;
  final String review;
  final int total;

  /// Quãng đường giao (km), chốt lúc khách đặt đơn.
  final double? distanceKm;

  /// Phí giao hàng khách trả, chốt lúc đặt đơn.
  final int? shipFee;

  /// Lúc giao xong. Thu nhập được tính theo ngày này.
  final DateTime? completedAt;

  /// Lý do người đi chợ hủy đơn. Khách tự hủy thì để trống.
  final String cancelReason;

  /// Số tiền khách trả khi nhận hàng: tiền hàng + phí giao.
  int get payable => total + (shipFee ?? 0);
  final OrderStatus status;
  final DateTime createdAt;

  factory GroceryOrder.fromMap(String id, Map<String, dynamic> map) =>
      GroceryOrder(
        id: id,
        customerId: map['customerId'] as String? ?? '',
        shopperId: map['shopperId'] as String?,
        items: (map['items'] as List<dynamic>? ?? [])
            .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        address: map['address'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        note: map['note'] as String? ?? '',
        rating: (map['rating'] as num?)?.toInt(),
        review: map['review'] as String? ?? '',
        total: (map['total'] as num? ?? 0).toInt(),
        distanceKm: (map['distanceKm'] as num?)?.toDouble(),
        shipFee: (map['shippingFee'] as num?)?.toInt(),
        completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
        cancelReason: map['cancelReason'] as String? ?? '',
        status: OrderStatus.values.byName(map['status'] as String? ?? 'pending'),
        createdAt:
            (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );

  Map<String, dynamic> toMap() => {
        'customerId': customerId,
        'shopperId': shopperId,
        'items': items.map((e) => e.toMap()).toList(),
        'address': address,
        'phone': phone,
        'note': note,
        'rating': rating,
        'review': review,
        'total': total,
        'distanceKm': distanceKm,
        'shippingFee': shipFee,
        'cancelReason': cancelReason,
        'completedAt':
            completedAt == null ? null : Timestamp.fromDate(completedAt!),
        'status': status.name,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

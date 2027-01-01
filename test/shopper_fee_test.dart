import 'package:di_cho_ho/features/orders/shipping_fee.dart';
import 'package:di_cho_ho/features/shopper/fake_map.dart';
import 'package:di_cho_ho/features/shopper/shopper_service.dart';
import 'package:di_cho_ho/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('phí quãng đường', () {
    test('không có km thì 0 đ', () => expect(distanceFee(0), 0));
    test('km đầu 10.000 đ', () => expect(distanceFee(1), 10000));
    test('km lẻ làm tròn lên', () => expect(distanceFee(2.3), 20000));
    test('km 2–20: 5.000 đ/km', () {
      expect(distanceFee(3), 20000);
      expect(distanceFee(20), 105000);
    });
    test('từ km 21: 3.500 đ/km', () {
      expect(distanceFee(21), 108500);
      expect(distanceFee(25), 122500);
    });
  });

  test('phí đổi theo buổi và số món', () {
    int fee(int hour, [int items = 2]) =>
        shippingFee(3, at: DateTime(2027, 1, 2, hour), itemCount: items);
    expect(fee(8), 20000);
    expect(fee(12), 24000);
    expect(fee(15), 22000);
    expect(fee(20), 26000);
    expect(fee(2), 26000);
    expect(fee(8, 7), 24000);
  });

  test('thu nhập trong ngày chỉ tính đơn đã hoàn thành trong ngày đó', () {
    GroceryOrder order(OrderStatus status, DateTime? completedAt) =>
        GroceryOrder(
          id: 'x',
          customerId: 'c',
          items: const [],
          address: 'a',
          total: 0,
          createdAt: DateTime(2027, 1, 1, 9),
          shipFee: 20000,
          status: status,
          completedAt: completedAt,
        );
    final today = DateTime(2027, 1, 2, 10);
    expect(
      incomeOn(today, [
        order(OrderStatus.done, today), // đặt hôm qua, giao xong hôm nay
        order(OrderStatus.done, DateTime(2027, 1, 1, 10)), // xong hôm qua
        order(OrderStatus.delivering, null),
        order(OrderStatus.cancelled, null),
      ]),
      20000,
    );
  });

  test('km giả lập ổn định theo mã đơn và trong khoảng 0.8–30', () {
    for (final id in ['abc', 'order123', 'XyZ987']) {
      final km = demoDistanceKm(id);
      expect(km, demoDistanceKm(id));
      expect(km, inInclusiveRange(0.8, 30));
    }
  });
}

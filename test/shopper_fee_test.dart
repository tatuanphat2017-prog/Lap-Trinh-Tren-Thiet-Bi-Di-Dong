import 'package:di_cho_ho/features/shopper/fake_map.dart';
import 'package:di_cho_ho/features/shopper/shopper_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shippingFee', () {
    test('không có km thì 0 đ', () {
      expect(shippingFee(null), 0);
      expect(shippingFee(0), 0);
    });
    test('km đầu 10.000 đ', () => expect(shippingFee(1), 10000));
    test('km lẻ làm tròn lên', () => expect(shippingFee(2.3), 20000));
    test('km 2–20: 5.000 đ/km', () {
      expect(shippingFee(3), 20000);
      expect(shippingFee(20), 105000);
    });
    test('từ km 21: 3.500 đ/km', () {
      expect(shippingFee(21), 108500);
      expect(shippingFee(25), 122500);
    });
  });

  test('km giả lập ổn định theo mã đơn và trong khoảng 0.8–30', () {
    for (final id in ['abc', 'order123', 'XyZ987']) {
      final km = demoDistanceKm(id);
      expect(km, demoDistanceKm(id));
      expect(km, inInclusiveRange(0.8, 30));
    }
  });
}

/// Phí giao hàng khách phải trả, tính theo quãng đường, buổi trong ngày và
/// số món của đơn. Muốn đổi giá thì chỉ sửa trong file này.
library;

/// Buổi đặt hàng và hệ số nhân phí quãng đường (tính theo phần trăm).
enum DayPart {
  morning('Buổi sáng', 100), // 05:00 - 10:59
  noon('Buổi trưa', 120), // 11:00 - 13:59
  afternoon('Buổi chiều', 110), // 14:00 - 17:59
  evening('Buổi tối', 130); // 18:00 - 04:59

  const DayPart(this.label, this.percent);

  final String label;
  final int percent;

  static DayPart of(DateTime time) => switch (time.hour) {
        >= 5 && < 11 => DayPart.morning,
        >= 11 && < 14 => DayPart.noon,
        >= 14 && < 18 => DayPart.afternoon,
        _ => DayPart.evening,
      };
}

/// Phí theo quãng đường, km lẻ làm tròn lên:
/// km đầu 10.000 đ, km 2-20 là 5.000 đ/km, từ km 21 là 3.500 đ/km.
int distanceFee(double distanceKm) {
  if (distanceKm <= 0) return 0;
  final km = distanceKm.ceil();
  final mid = (km - 1).clamp(0, 19);
  final far = (km - 20).clamp(0, 1 << 30);
  return 10000 + mid * 5000 + far * 3500;
}

/// Đơn trên 5 món: phụ thu 2.000 đ cho mỗi món tiếp theo.
int itemSurcharge(int itemCount) => itemCount > 5 ? (itemCount - 5) * 2000 : 0;

/// Tổng phí giao, làm tròn đến 1.000 đ.
int shippingFee(double distanceKm, {required DateTime at, required int itemCount}) {
  if (distanceKm <= 0) return 0;
  final byDistance = distanceFee(distanceKm) * DayPart.of(at).percent / 100;
  return ((byDistance + itemSurcharge(itemCount)) / 1000).round() * 1000;
}

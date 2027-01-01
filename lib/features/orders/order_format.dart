import '../../models/order.dart';

/// 25000 -> "25.000 đ"
String money(int value) =>
    '${value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')} đ';

String dateText(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}';
}

String statusText(OrderStatus status) => switch (status) {
      OrderStatus.pending => 'Chờ người nhận',
      OrderStatus.accepted => 'Đã nhận đơn',
      OrderStatus.shopping => 'Đang mua',
      OrderStatus.delivering => 'Đang giao',
      OrderStatus.done => 'Hoàn thành',
      OrderStatus.cancelled => 'Đã hủy',
    };

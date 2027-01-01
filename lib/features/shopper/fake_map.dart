import 'dart:math';

import 'package:flutter/material.dart';

/// Quãng đường giả lập cho đồ án: sinh từ mã đơn nên mỗi đơn luôn ra
/// cùng một số km (0.8–30 km), không cần định vị thật.
double demoDistanceKm(String orderId) {
  final r = Random(_seed(orderId));
  final km = 0.8 + r.nextDouble() * 29.2;
  return (km * 10).roundToDouble() / 10;
}

/// Hash tự viết để kết quả giống nhau trên mọi máy (String.hashCode không đảm bảo).
int _seed(String s) {
  var h = 17;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

/// Bản đồ giả: đường phố, tuyến đi từ chợ đến nhà khách.
class FakeRouteMap extends StatelessWidget {
  const FakeRouteMap({
    super.key,
    required this.orderId,
    required this.distanceKm,
    this.height = 180,
  });

  final String orderId;
  final double distanceKm;
  final double height;

  @override
  Widget build(BuildContext context) {
    final minutes = (distanceKm / 25 * 60).ceil() + 3; // ~25 km/h trong phố
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MapPainter(
                  seed: _seed(orderId),
                  routeColor: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Positioned(
              left: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 4),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.route, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${distanceKm.toStringAsFixed(1)} km · ~$minutes phút',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              right: 8,
              bottom: 6,
              child: Text(
                'Bản đồ minh họa',
                style: TextStyle(fontSize: 10, color: Colors.black45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.seed, required this.routeColor});

  final int seed;
  final Color routeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(seed);
    final w = size.width, h = size.height;

    // Nền và vài khu công viên / hồ nước.
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF1EFE8));
    for (var i = 0; i < 3; i++) {
      final rect = Rect.fromLTWH(
        r.nextDouble() * w * 0.8,
        r.nextDouble() * h * 0.7,
        40 + r.nextDouble() * 60,
        30 + r.nextDouble() * 40,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = i == 0 ? const Color(0xFFB9DDF5) : const Color(0xFFCDE8C4),
      );
    }

    // Lưới đường phố.
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 6;
    final minor = Paint()
      ..color = Colors.white
      ..strokeWidth = 3;
    for (var x = 20.0 + r.nextDouble() * 30; x < w; x += 45 + r.nextDouble() * 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), r.nextBool() ? road : minor);
    }
    for (var y = 15.0 + r.nextDouble() * 25; y < h; y += 35 + r.nextDouble() * 30) {
      canvas.drawLine(Offset(0, y), Offset(w, y), r.nextBool() ? road : minor);
    }

    // Tuyến đường dạng bậc thang từ chợ (trái dưới) đến nhà khách (phải trên).
    final start = Offset(w * (0.1 + r.nextDouble() * 0.15), h * (0.7 + r.nextDouble() * 0.15));
    final end = Offset(w * (0.75 + r.nextDouble() * 0.15), h * (0.2 + r.nextDouble() * 0.2));
    final path = Path()..moveTo(start.dx, start.dy);
    var p = start;
    const turns = 3;
    for (var i = 1; i <= turns; i++) {
      final t = i / turns;
      final nx = start.dx + (end.dx - start.dx) * t;
      final ny = start.dy + (end.dy - start.dy) * t;
      path.lineTo(nx, p.dy);
      path.lineTo(nx, ny);
      p = Offset(nx, ny);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = routeColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = routeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    _pin(canvas, start, Colors.orange, 'Chợ');
    _pin(canvas, end, Colors.redAccent, 'Nhà khách');
  }

  void _pin(Canvas canvas, Offset at, Color color, String label) {
    canvas.drawCircle(at, 11, Paint()..color = Colors.white);
    canvas.drawCircle(at, 8, Paint()..color = color);
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.white70,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at + Offset(-tp.width / 2, 12));
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.seed != seed || old.routeColor != routeColor;
}

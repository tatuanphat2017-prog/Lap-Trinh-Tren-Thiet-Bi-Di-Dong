import 'package:flutter/material.dart';

import '../../models/order.dart';
import 'order_service.dart';

/// Chấm sao và nhận xét cho đơn đã hoàn thành.
class RatingSection extends StatefulWidget {
  const RatingSection({super.key, required this.order});

  final GroceryOrder order;

  @override
  State<RatingSection> createState() => _RatingSectionState();
}

class _RatingSectionState extends State<RatingSection> {
  late int _rating = widget.order.rating ?? 0;
  late final _review = TextEditingController(text: widget.order.review);
  bool _busy = false;

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    var message = 'Cảm ơn bạn đã đánh giá.';
    try {
      await OrderService.rate(widget.order.id, _rating, _review.text.trim());
    } catch (_) {
      message = 'Không gửi được đánh giá.';
    }
    if (mounted) setState(() => _busy = false);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        const Text('Đánh giá đơn hàng'),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var star = 1; star <= 5; star++)
              IconButton(
                onPressed: () => setState(() => _rating = star),
                icon: Icon(
                  star <= _rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
              ),
          ],
        ),
        TextField(
          controller: _review,
          maxLength: 200,
          decoration: const InputDecoration(labelText: 'Nhận xét'),
        ),
        FilledButton.tonal(
          onPressed: _busy || _rating == 0 ? null : _save,
          child: const Text('Gửi đánh giá'),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../shopper/shopper_widgets.dart';
import 'order_format.dart';

/// Thanh tiến trình nằm ngang, dùng cho cả khách và người đi chợ.
class StatusStepper extends StatelessWidget {
  const StatusStepper({super.key, required this.steps, required this.current});

  final List<OrderStatus> steps;
  final OrderStatus current;

  @override
  Widget build(BuildContext context) {
    final reached = steps.indexOf(current);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: i <= reached
                      ? statusColor(steps[i])
                      : Colors.grey.shade300,
                  child: Icon(
                    i < reached ? Icons.check : Icons.circle,
                    size: i < reached ? 16 : 8,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText(steps[i]),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

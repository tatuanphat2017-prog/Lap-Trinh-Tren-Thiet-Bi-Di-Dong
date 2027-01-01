import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../orders/order_format.dart';
import 'shopper_order_screen.dart';
import 'shopper_service.dart';
import 'shopper_widgets.dart';

/// Huy phụ trách: nhận đơn, tick món đã mua, cập nhật trạng thái, thu nhập.
class ShopperScreen extends StatefulWidget {
  const ShopperScreen({super.key});

  @override
  State<ShopperScreen> createState() => _ShopperScreenState();
}

class _ShopperScreenState extends State<ShopperScreen> {
  // Tạo stream một lần để không đăng ký lại mỗi lần build.
  final _pending = ShopperService.pendingOrders();
  final _mineActive = ShopperService.myOrders();
  final _mineDone = ShopperService.myOrders();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Người đi chợ'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.fiber_new), text: 'Đơn mới'),
              Tab(icon: Icon(Icons.directions_run), text: 'Đang làm'),
              Tab(icon: Icon(Icons.account_balance_wallet), text: 'Thu nhập'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PendingTab(stream: _pending),
            StreamBuilder(
              stream: _mineActive,
              builder: (context, s) => _guard(
                s,
                (orders) => _ActiveTab(
                  orders: orders
                      .where((o) => const [
                            OrderStatus.accepted,
                            OrderStatus.shopping,
                            OrderStatus.delivering,
                          ].contains(o.status))
                      .toList(),
                ),
              ),
            ),
            StreamBuilder(
              stream: _mineDone,
              builder: (context, s) => _guard(
                s,
                (orders) => _IncomeTab(
                  orders: orders.where((o) => o.status == OrderStatus.done).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _guard(
  AsyncSnapshot<List<GroceryOrder>> s,
  Widget Function(List<GroceryOrder>) builder,
) {
  if (s.hasError) return const Center(child: Text('Không tải được đơn.'));
  if (!s.hasData) return const Center(child: CircularProgressIndicator());
  return builder(s.data!);
}

void _open(BuildContext context, String id) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ShopperOrderScreen(orderId: id)),
    );

// ───────────────────────── Đơn mới ─────────────────────────

class _PendingTab extends StatefulWidget {
  const _PendingTab({required this.stream});

  final Stream<List<GroceryOrder>> stream;

  @override
  State<_PendingTab> createState() => _PendingTabState();
}

class _PendingTabState extends State<_PendingTab> {
  String? _accepting;
  bool _showCancelled = false;

  Future<void> _accept(GroceryOrder order) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _accepting = order.id);
    try {
      final ok = await ShopperService.accept(order.id);
      if (!mounted) return;
      if (ok) {
        _open(context, order.id);
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Đơn đã có người khác nhận hoặc bị hủy.')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Không nhận được đơn, thử lại sau.')),
      );
    } finally {
      if (mounted) setState(() => _accepting = null);
    }
  }

  Widget _list(List<GroceryOrder> orders) {
    if (orders.isEmpty) {
      return EmptyView(
        icon: Icons.inbox,
        text: _showCancelled
            ? 'Chưa có đơn nào bị hủy.'
            : 'Chưa có đơn mới. Đơn sẽ tự hiện khi khách đặt.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final order = orders[i];
        // Đơn đã hủy chỉ xem lại, không nhận được.
        if (order.status == OrderStatus.cancelled) {
          return ShopperOrderCard(
            order: order,
            onTap: () => _open(context, order.id),
          );
        }
        final loading = _accepting == order.id;
        return ShopperOrderCard(
          order: order,
          trailing: const SizedBox.shrink(),
          action: FilledButton.icon(
            onPressed: _accepting == null ? () => _accept(order) : null,
            icon: loading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('Nhận đơn'),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: widget.stream,
      builder: (context, s) => _guard(s, (orders) {
        final pending =
            orders.where((o) => o.status == OrderStatus.pending).toList();
        // Đơn hủy mới nhất lên đầu.
        final cancelled = orders
            .where((o) => o.status == OrderStatus.cancelled)
            .toList()
            .reversed
            .toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text('Đơn mới (${pending.length})'),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Đã hủy (${cancelled.length})'),
                    ),
                  ],
                  selected: {_showCancelled},
                  onSelectionChanged: (set) =>
                      setState(() => _showCancelled = set.first),
                ),
              ),
            ),
            Expanded(child: _list(_showCancelled ? cancelled : pending)),
          ],
        );
      }),
    );
  }
}

// ───────────────────────── Đang làm ─────────────────────────

class _ActiveTab extends StatelessWidget {
  const _ActiveTab({required this.orders});

  final List<GroceryOrder> orders;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const EmptyView(
        icon: Icons.assignment_turned_in,
        text: 'Bạn chưa có đơn nào đang làm.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: orders.length,
      itemBuilder: (context, i) => ShopperOrderCard(
        order: orders[i],
        onTap: () => _open(context, orders[i].id),
      ),
    );
  }
}

// ───────────────────────── Thu nhập ─────────────────────────

class _IncomeTab extends StatelessWidget {
  const _IncomeTab({required this.orders});

  final List<GroceryOrder> orders;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = orders.fold(0, (sum, o) => sum + feeOf(o));
    final today = incomeOn(DateTime.now(), orders);
    final km = orders.fold(0.0, (sum, o) => sum + kmOf(o));
    final rated = orders.where((o) => o.rating != null).toList();
    final avg = rated.isEmpty
        ? null
        : rated.fold(0, (sum, o) => sum + o.rating!) / rated.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tổng thu nhập', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 4),
              Text(
                money(total),
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hôm nay: ${money(today)}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _Stat(icon: Icons.check_circle, label: 'Đơn xong', value: '${orders.length}'),
            _Stat(icon: Icons.route, label: 'Tổng km', value: km.toStringAsFixed(1)),
            _Stat(
              icon: Icons.star,
              label: 'Đánh giá',
              value: avg == null ? '–' : avg.toStringAsFixed(1),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Lịch sử đơn hoàn thành', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (orders.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: EmptyView(
              icon: Icons.savings,
              text: 'Hoàn thành đơn đầu tiên để có thu nhập.',
            ),
          )
        else
          for (final o in orders)
            Card(
              child: ListTile(
                onTap: () => _open(context, o.id),
                leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
                title: Text('${o.items.length} món · ${kmOf(o).toStringAsFixed(1)} km'),
                subtitle: Text(
                  '${dateText(o.completedAt ?? o.createdAt)}'
                  '${o.rating != null ? '  ·  ${'★' * o.rating!}' : ''}',
                ),
                trailing: Text(
                  '+${money(feeOf(o))}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleLarge),
                Text(label, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      );
}

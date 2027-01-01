import 'package:flutter/material.dart';

import '../orders/checkout_screen.dart';
import 'cart.dart';
import 'product_widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// Mở màn hình đặt đơn của Bảo, đặt xong thì làm trống giỏ.
  Future<void> _checkout(BuildContext context) async {
    final ordered = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(items: Cart.instance.toOrderItems()),
      ),
    );
    if (ordered == true) Cart.instance.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Cart.instance;
    return ListenableBuilder(
      listenable: cart,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Giỏ hàng'),
          actions: [
            if (!cart.isEmpty)
              TextButton(onPressed: cart.clear, child: const Text('Xóa hết')),
          ],
        ),
        body: cart.isEmpty
            ? const Center(child: Text('Giỏ hàng đang trống.'))
            : ListView(
                children: [for (final item in cart.items) _CartTile(item)],
              ),
        bottomNavigationBar: cart.isEmpty
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tổng: ${formatPrice(cart.total)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      FilledButton(
                        onPressed: () => _checkout(context),
                        child: const Text('Đặt hàng'),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile(this.item);

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final cart = Cart.instance;
    final product = item.product;
    return ListTile(
      leading: SizedBox.square(
        dimension: 56,
        child: ProductImage(product.imageUrl),
      ),
      title: Text(product.name),
      subtitle: Text('${formatPrice(product.price)}/${product.unit}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Bớt',
            icon: const Icon(Icons.remove),
            onPressed: () => cart.setQuantity(product, item.quantity - 1),
          ),
          Text('${item.quantity}'),
          IconButton(
            tooltip: 'Thêm',
            icon: const Icon(Icons.add),
            onPressed: () => cart.setQuantity(product, item.quantity + 1),
          ),
        ],
      ),
    );
  }
}

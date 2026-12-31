import 'package:flutter/material.dart';

import '../../models/product.dart';
import 'cart.dart';
import 'product_widgets.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen(this.product, {super.key});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  void _addToCart() {
    Cart.instance.add(widget.product, _quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã thêm ${widget.product.name} vào giỏ.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(product.name), actions: const [CartButton()]),
      body: ListView(
        children: [
          SizedBox(height: 280, child: ProductImage(product.imageUrl)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: text.headlineSmall),
                const SizedBox(height: 4),
                Text('Danh mục: ${product.category}'),
                const SizedBox(height: 8),
                Text(
                  '${formatPrice(product.price)}/${product.unit}',
                  style: text.titleLarge?.copyWith(color: Colors.green),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Số lượng'),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Bớt',
                      icon: const Icon(Icons.remove),
                      onPressed: _quantity > 1
                          ? () => setState(() => _quantity--)
                          : null,
                    ),
                    Text('$_quantity', style: text.titleMedium),
                    IconButton(
                      tooltip: 'Thêm',
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => _quantity++),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _addToCart,
            child: Text(
              'Thêm vào giỏ (${formatPrice(product.price * _quantity)})',
            ),
          ),
        ),
      ),
    );
  }
}

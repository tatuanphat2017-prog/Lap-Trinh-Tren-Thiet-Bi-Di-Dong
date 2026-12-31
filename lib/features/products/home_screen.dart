import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../orders/order_list_screen.dart';
import 'cart.dart';
import 'product_detail_screen.dart';
import 'product_service.dart';
import 'product_widgets.dart';

/// Lãng phụ trách: danh mục, sản phẩm, tìm kiếm, giỏ hàng.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Tạo stream một lần ở đây, không tạo trong build().
  final _products = ProductService.watchAll();
  final _search = TextEditingController();

  /// null nghĩa là "Tất cả".
  String? _category;

  @override
  void initState() {
    super.initState();
    // Đăng nhập tài khoản khác thì không thấy giỏ của người trước.
    Cart.instance.clear();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Product> _filter(List<Product> all) {
    final keyword = removeAccents(_search.text.trim());
    return all
        .where((p) => _category == null || p.category == _category)
        .where((p) => removeAccents(p.name).contains(keyword))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đi chợ hộ'),
        actions: [
          IconButton(
            tooltip: 'Đơn của tôi',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrderListScreen()),
            ),
          ),
          const CartButton(),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: _products,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Không tải được sản phẩm.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snapshot.data!;
          final categories = {for (final p in all) p.category}.toList()..sort();
          final visible = _filter(all);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Tìm món cần mua',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _categoryChip('Tất cả', null),
                    for (final c in categories) _categoryChip(c, c),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? const Center(child: Text('Không có sản phẩm nào.'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 220,
                              mainAxisExtent: 250,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: visible.length,
                        itemBuilder: (_, i) => _ProductCard(visible[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _categoryChip(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: _category == value,
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: ProductImage(product.imageUrl),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatPrice(product.price)}/${product.unit}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Thêm vào giỏ',
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                    onPressed: () => Cart.instance.add(product),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

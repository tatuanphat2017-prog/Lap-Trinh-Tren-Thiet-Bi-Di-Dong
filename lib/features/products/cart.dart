import 'package:flutter/foundation.dart';

import '../../models/order.dart';
import '../../models/product.dart';

/// Một dòng trong giỏ.
class CartItem {
  const CartItem(this.product, this.quantity);

  final Product product;
  final int quantity;

  int get subtotal => product.price * quantity;
}

/// Giỏ hàng dùng chung cho cả app, chỉ lưu trong bộ nhớ.
class Cart extends ChangeNotifier {
  Cart._();

  static final instance = Cart._();

  // Khóa là id sản phẩm, nên thêm trùng món thì chỉ tăng số lượng.
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);

  int get total => _items.values.fold(0, (sum, item) => sum + item.subtotal);

  void add(Product product, [int quantity = 1]) {
    final current = _items[product.id]?.quantity ?? 0;
    setQuantity(product, current + quantity);
  }

  /// Số lượng bằng 0 thì bỏ món khỏi giỏ.
  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      _items.remove(product.id);
    } else {
      _items[product.id] = CartItem(product, quantity);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// Đổi giỏ hàng thành danh sách món để đặt đơn.
  List<OrderItem> toOrderItems() => [
    for (final item in _items.values)
      OrderItem(
        productId: item.product.id,
        name: item.product.name,
        price: item.product.price,
        unit: item.product.unit,
        quantity: item.quantity,
      ),
  ];
}

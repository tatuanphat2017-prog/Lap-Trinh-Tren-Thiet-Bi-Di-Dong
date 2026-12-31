import 'package:flutter/material.dart';

import 'cart.dart';
import 'cart_screen.dart';

/// 25000 thành "25.000đ".
String formatPrice(int price) {
  final text = price.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}.',
  );
  return '$textđ';
}

/// Bỏ dấu và viết thường, để gõ "ca chua" vẫn tìm được "Cà chua".
String removeAccents(String text) {
  const groups = {
    'a': 'àáảãạăằắẳẵặâầấẩẫậ',
    'e': 'èéẻẽẹêềếểễệ',
    'i': 'ìíỉĩị',
    'o': 'òóỏõọôồốổỗộơờớởỡợ',
    'u': 'ùúủũụưừứửữự',
    'y': 'ỳýỷỹỵ',
    'd': 'đ',
  };
  var result = text.toLowerCase();
  groups.forEach((plain, accented) {
    result = result.replaceAll(RegExp('[$accented]'), plain);
  });
  return result;
}

/// Ảnh sản phẩm: nhận link http hoặc đường dẫn trong thư mục assets.
class ProductImage extends StatelessWidget {
  const ProductImage(this.url, {super.key});

  final String url;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: Color(0xFFE8F5E9),
      child: Center(child: Icon(Icons.shopping_basket, color: Colors.green)),
    );
    if (url.isEmpty) return placeholder;
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return Image.asset(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// Nút giỏ hàng trên AppBar, có số món.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Cart.instance,
      builder: (context, _) => IconButton(
        tooltip: 'Giỏ hàng',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        ),
        icon: Badge.count(
          count: Cart.instance.count,
          isLabelVisible: !Cart.instance.isEmpty,
          child: const Icon(Icons.shopping_cart),
        ),
      ),
    );
  }
}

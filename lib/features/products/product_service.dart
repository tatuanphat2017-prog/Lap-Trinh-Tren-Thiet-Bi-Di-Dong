import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/product.dart';

/// Đọc sản phẩm từ collection `products`.
class ProductService {
  ProductService._();

  static final _products = FirebaseFirestore.instance.collection('products');

  static Stream<List<Product>> watchAll() => _products
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Product.fromMap(doc.id, doc.data()))
            .toList(),
      );
}

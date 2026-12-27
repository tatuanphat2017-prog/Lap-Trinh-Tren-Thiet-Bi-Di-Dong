/// Một món hàng, lưu ở collection `products`.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String category;

  /// Giá một đơn vị, tính bằng đồng.
  final int price;

  /// Ví dụ: kg, bó, hộp.
  final String unit;
  final String imageUrl;

  factory Product.fromMap(String id, Map<String, dynamic> map) => Product(
        id: id,
        name: map['name'] as String? ?? '',
        category: map['category'] as String? ?? '',
        price: (map['price'] as num? ?? 0).toInt(),
        unit: map['unit'] as String? ?? '',
        imageUrl: map['imageUrl'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'category': category,
        'price': price,
        'unit': unit,
        'imageUrl': imageUrl,
      };
}

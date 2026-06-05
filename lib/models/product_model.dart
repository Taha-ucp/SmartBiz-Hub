class Product {
  final int productId;
  final String productName;
  final String category;
  final double price;
  final int stockQuantity;

  const Product({
    required this.productId,
    required this.productName,
    required this.category,
    required this.price,
    required this.stockQuantity,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: json['product_id'],
      productName: json['product_name'],
      category: json['category'] ?? '',
      price: double.parse(json['price'].toString()),
      stockQuantity: json['stock_quantity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'category': category,
      'price': price,
      'stock_quantity': stockQuantity,
    };
  }
}

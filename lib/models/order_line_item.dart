class OrderLineItem {
  final String? productId;
  final String name;
  final int quantity;
  final double unitPricePkr;
  final String emoji;

  const OrderLineItem({
    this.productId,
    required this.name,
    required this.quantity,
    required this.unitPricePkr,
    this.emoji = '📦',
  });

  double get lineTotal => quantity * unitPricePkr;

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    final product = json['products'];
    String name = 'Product';
    String emoji = '📦';

    if (product is Map<String, dynamic>) {
      name = product['name'] as String? ?? name;
      final imageUrl = product['image_url'] as String?;
      if (imageUrl != null &&
          imageUrl.isNotEmpty &&
          !imageUrl.startsWith('http')) {
        emoji = imageUrl;
      }
    }

    return OrderLineItem(
      productId: json['product_id'] as String?,
      name: name,
      quantity: (json['quantity'] as num).toInt(),
      unitPricePkr: (json['price'] as num).toDouble(),
      emoji: emoji,
    );
  }

  Map<String, dynamic> toInsertMap(String orderId) => {
        'order_id': orderId,
        'product_id': productId,
        'quantity': quantity,
        'price': unitPricePkr,
      };
}

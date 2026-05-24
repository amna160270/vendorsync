import 'product_model.dart';

class CartItemModel {
  /// Supabase `cart_items.id`; null for local-only carts (e.g. POS).
  final String? id;
  final ProductModel product;
  int quantity;

  CartItemModel({
    this.id,
    required this.product,
    this.quantity = 1,
  });

  double get lineTotal => product.pricePkr * quantity;

  String get key => id ?? '${product.vendorId}_${product.id}';

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final productData = json['products'];
    if (productData is! Map<String, dynamic>) {
      throw FormatException('Cart item missing product join');
    }

    return CartItemModel(
      id: json['id'] as String,
      product: ProductModel.fromJson(productData),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

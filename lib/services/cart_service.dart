import '../models/cart_item_model.dart';
import 'product_service.dart';
import 'supabase_service.dart';

class CartService {
  CartService._();

  static const _cartSelect =
      'id, quantity, product_id, products(${ProductService.selectColumns})';

  static Future<List<CartItemModel>> fetchCartItems() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return [];

    final rows = await supabase
        .from('cart_items')
        .select(_cartSelect)
        .eq('user_id', uid)
        .order('id');

    return (rows as List)
        .map((row) => CartItemModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  static Future<CartItemModel> insertItem({
    required String productId,
    required int quantity,
  }) async {
    final uid = supabase.auth.currentUser!.id;

    final row = await supabase
        .from('cart_items')
        .insert({
          'user_id': uid,
          'product_id': productId,
          'quantity': quantity,
        })
        .select(_cartSelect)
        .single();

    return CartItemModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<CartItemModel> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    final row = await supabase
        .from('cart_items')
        .update({'quantity': quantity})
        .eq('id', cartItemId)
        .select(_cartSelect)
        .single();

    return CartItemModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<void> deleteItem(String cartItemId) async {
    await supabase.from('cart_items').delete().eq('id', cartItemId);
  }

  static Future<void> clearCart() async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return;
    await supabase.from('cart_items').delete().eq('user_id', uid);
  }

  static Future<CartItemModel?> findItemForProduct(String productId) async {
    final uid = supabase.auth.currentUser?.id;
    if (uid == null) return null;

    final row = await supabase
        .from('cart_items')
        .select(_cartSelect)
        .eq('user_id', uid)
        .eq('product_id', productId)
        .maybeSingle();

    if (row == null) return null;
    return CartItemModel.fromJson(Map<String, dynamic>.from(row));
  }
}

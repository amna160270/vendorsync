import '../models/product_model.dart';
import 'supabase_service.dart';

class ProductService {
  ProductService._();

  static const _select =
      'id, vendor_id, name, description, price, stock, category, image_url, created_at, is_active, vendors(shop_name)';

  static const String selectColumns = _select;

  static Future<List<ProductModel>> fetchActiveProducts() async {
    final rows = await supabase
        .from('products')
        .select(_select)
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => ProductModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  static Future<List<ProductModel>> fetchVendorProducts(String vendorId) async {
    final rows = await supabase
        .from('products')
        .select(_select)
        .eq('vendor_id', vendorId)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((row) => ProductModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  static Future<ProductModel> insertProduct(ProductModel product) async {
    final row = await supabase
        .from('products')
        .insert(product.toInsertMap())
        .select(_select)
        .single();

    return ProductModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<ProductModel> updateProduct(ProductModel product) async {
    final row = await supabase
        .from('products')
        .update(product.toUpdateMap())
        .eq('id', product.id)
        .select(_select)
        .single();

    return ProductModel.fromJson(Map<String, dynamic>.from(row));
  }

  static Future<void> deleteProduct(String productId) async {
    await supabase.from('products').delete().eq('id', productId);
  }

  static Future<void> updateStock(String productId, int stock) async {
    await supabase.from('products').update({
      'stock': stock,
      'is_active': stock > 0,
    }).eq('id', productId);
  }
}

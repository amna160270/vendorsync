import '../models/cart_item_model.dart';
import '../models/pos_sale_model.dart';
import 'supabase_service.dart';

class PosService {
  PosService._();

  static Future<PosSaleRecord> completeSale({
    required String vendorId,
    required List<CartItemModel> items,
    required double totalPkr,
    required String paymentMethod,
    double subtotalPkr = 0,
    double discountPkr = 0,
  }) async {
    if (items.isEmpty) {
      throw Exception('Cart is empty');
    }

    final saleRow = await supabase
        .from('pos_sales')
        .insert({
          'vendor_id': vendorId,
          'total': totalPkr,
          'payment_method': paymentMethod.toLowerCase(),
        })
        .select('id, total, payment_method, created_at')
        .single();

    final saleId = saleRow['id'] as String;

    final lineRows = items
        .map(
          (item) => {
            'pos_sale_id': saleId,
            'product_id': item.product.id,
            'quantity': item.quantity,
            'price': item.product.pricePkr,
          },
        )
        .toList();

    await supabase.from('pos_sale_items').insert(lineRows);

    return PosSaleRecord(
      id: saleId,
      subtotalPkr: subtotalPkr > 0 ? subtotalPkr : totalPkr,
      discountPkr: discountPkr,
      totalPkr: (saleRow['total'] as num).toDouble(),
      createdAt: DateTime.parse(saleRow['created_at'] as String),
      productNames: items.map((i) => i.product.name).toList(),
      paymentMethod: saleRow['payment_method'] as String? ?? paymentMethod,
      synced: true,
      vendorId: vendorId,
      lineItems: items
          .map(
            (i) => PosSaleLinePayload(
              productId: i.product.id,
              productName: i.product.name,
              quantity: i.quantity,
              unitPricePkr: i.product.pricePkr,
            ),
          )
          .toList(),
    );
  }

  static Future<List<PosSaleRecord>> fetchTodaySales(String vendorId) async {
    final start = DateTime.now();
    final dayStart =
        DateTime(start.year, start.month, start.day).toIso8601String();

    final rows = await supabase
        .from('pos_sales')
        .select(
          'id, total, payment_method, created_at, pos_sale_items(quantity, price, products(name))',
        )
        .eq('vendor_id', vendorId)
        .gte('created_at', dayStart)
        .order('created_at', ascending: false);

    return (rows as List).map((row) {
      final map = Map<String, dynamic>.from(row as Map);
      final items = map['pos_sale_items'] as List? ?? [];
      final names = <String>[];
      for (final item in items) {
        final itemMap = Map<String, dynamic>.from(item as Map);
        final product = itemMap['products'];
        if (product is Map && product['name'] != null) {
          names.add(product['name'] as String);
        }
      }
      final total = (map['total'] as num).toDouble();
      return PosSaleRecord(
        id: map['id'] as String,
        subtotalPkr: total,
        discountPkr: 0,
        totalPkr: total,
        createdAt: DateTime.parse(map['created_at'] as String),
        productNames: names,
        paymentMethod: map['payment_method'] as String? ?? 'cash',
        synced: true,
        vendorId: vendorId,
      );
    }).toList();
  }
}

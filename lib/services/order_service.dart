import '../core/errors/checkout_exception.dart';
import '../models/cart_item_model.dart';
import '../models/order_line_item.dart';
import '../models/order_model.dart';
import 'supabase_service.dart';

class OrderService {
  OrderService._();

  static const _orderSelect = '''
id, customer_id, vendor_id, total, status, payment_method,
shipping_name, shipping_phone, shipping_address, shipping_city,
delivery_fee, courier, tracking_id, created_at,
vendors(shop_name),
order_items(id, product_id, quantity, price, products(name, image_url, category))
''';

  static Future<List<OrderModel>> fetchCustomerOrders(String customerId) async {
    final rows = await supabase
        .from('orders')
        .select(_orderSelect)
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);

    return _mapOrders(rows);
  }

  static Future<List<OrderModel>> fetchVendorOrders(String vendorId) async {
    final rows = await supabase
        .from('orders')
        .select(_orderSelect)
        .eq('vendor_id', vendorId)
        .order('created_at', ascending: false);

    return _mapOrders(rows);
  }

  static Future<OrderModel?> fetchOrderById(String orderId) async {
    final row = await supabase
        .from('orders')
        .select(_orderSelect)
        .eq('id', orderId)
        .maybeSingle();

    if (row == null) return null;
    return OrderModel.fromJson(Map<String, dynamic>.from(row));
  }

  /// Creates one order per vendor. Returns the first order id (master display id).
  static Future<String> placeCheckout({
    required String customerId,
    required String customerName,
    required String phone,
    required String address,
    required String city,
    required String paymentMethod,
    required Map<String, List<CartItemModel>> itemsByVendor,
    required double deliveryFeeTotal,
    required double discountTotal,
  }) async {
    final vendorCount = itemsByVendor.length;
    if (vendorCount == 0) {
      throw CheckoutException('Your cart is empty');
    }

    await _validateStock(itemsByVendor);

    final deliveryPerVendor = deliveryFeeTotal / vendorCount;
    final discountPerVendor = discountTotal / vendorCount;

    String? firstOrderId;
    final createdOrderIds = <String>[];

    try {
      for (final entry in itemsByVendor.entries) {
        final vendorId = entry.key;
        final items = entry.value;
        if (items.isEmpty) continue;

        final subtotal = items.fold<double>(0, (s, i) => s + i.lineTotal);
        var orderTotal = subtotal + deliveryPerVendor - discountPerVendor;
        if (orderTotal < 0) orderTotal = 0;

        final orderRow = await supabase
            .from('orders')
            .insert({
              'customer_id': customerId,
              'vendor_id': vendorId,
              'total': orderTotal,
              'status': 'pending',
              'payment_method': paymentMethod,
              'shipping_name': customerName,
              'shipping_phone': phone,
              'shipping_address': address,
              'shipping_city': city,
              'delivery_fee': deliveryPerVendor,
            })
            .select('id')
            .single();

        final orderId = orderRow['id'] as String;
        createdOrderIds.add(orderId);
        firstOrderId ??= orderId;

        final lineRows = items
            .map(
              (item) => OrderLineItem(
                productId: item.product.id,
                name: item.product.name,
                quantity: item.quantity,
                unitPricePkr: item.product.pricePkr,
                emoji: item.product.imageEmoji,
              ).toInsertMap(orderId),
            )
            .toList();

        await supabase.from('order_items').insert(lineRows);
      }
    } catch (e) {
      for (final orderId in createdOrderIds.reversed) {
        await _deleteOrder(orderId);
      }
      if (e is CheckoutException) rethrow;
      throw CheckoutException(CheckoutException.friendlyMessage(e));
    }

    if (firstOrderId == null) {
      throw CheckoutException('No orders were created');
    }
    return firstOrderId;
  }

  static Future<void> _validateStock(
    Map<String, List<CartItemModel>> itemsByVendor,
  ) async {
    for (final items in itemsByVendor.values) {
      for (final item in items) {
        final row = await supabase
            .from('products')
            .select('stock, name, is_active')
            .eq('id', item.product.id)
            .maybeSingle();

        if (row == null || row['is_active'] != true) {
          throw CheckoutException(
            '${item.product.name} is no longer available',
          );
        }

        final stock = (row['stock'] as num?)?.toInt() ?? 0;
        final name = (row['name'] as String?) ?? item.product.name;

        if (item.quantity > stock) {
          throw CheckoutException(
            '$name only has $stock in stock (your cart has ${item.quantity})',
          );
        }
      }
    }
  }

  static Future<void> _deleteOrder(String orderId) async {
    try {
      await supabase.from('orders').delete().eq('id', orderId);
    } catch (_) {}
  }

  static Future<OrderModel> updateOrderStatus({
    required String orderId,
    required String status,
    String? courier,
    String? trackingId,
  }) async {
    final payload = <String, dynamic>{'status': status};
    if (courier != null) payload['courier'] = courier;
    if (trackingId != null) payload['tracking_id'] = trackingId;

    final row = await supabase
        .from('orders')
        .update(payload)
        .eq('id', orderId)
        .select(_orderSelect)
        .single();

    return OrderModel.fromJson(Map<String, dynamic>.from(row));
  }

  static List<OrderModel> _mapOrders(dynamic rows) {
    return (rows as List)
        .map((row) => OrderModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }
}

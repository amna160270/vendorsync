import 'package:flutter/foundation.dart';

import '../core/errors/checkout_exception.dart';
import '../models/cart_item_model.dart';
import '../models/enums/order_status.dart';
import '../models/order_line_item.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../services/supabase_service.dart';

class OrderProvider extends ChangeNotifier {
  final List<OrderModel> _orders = [];

  bool _isLoading = false;
  String? _lastError;
  String? _loadedForKey;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  int get pendingCount =>
      _orders.where((o) => o.status == OrderStatus.pending).length;

  int pendingCountForVendor(String vendorId) => _orders
      .where(
        (o) => o.vendorId == vendorId && o.status == OrderStatus.pending,
      )
      .length;

  int countForVendor(String vendorId, OrderStatus status) => _orders
      .where((o) => o.vendorId == vendorId && o.status == status)
      .length;

  List<OrderModel> ordersForVendor(String vendorId) =>
      _orders.where((o) => o.vendorId == vendorId).toList();

  List<OrderModel> ordersForCustomer(String customerId) {
    if (customerId.isEmpty) return [];
    final list = _orders.where((o) => o.customerId == customerId).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  OrderModel? orderById(String id) {
    final normalized = id.replaceFirst('#', '').toLowerCase();
    for (final order in _orders) {
      if (order.id == id) return order;
      if (order.id.replaceAll('-', '').toLowerCase().startsWith(normalized)) {
        return order;
      }
      if (order.displayId.replaceFirst('#', '').toLowerCase() ==
          normalized) {
        return order;
      }
    }
    return null;
  }

  Future<void> loadCustomerOrders(String customerId) async {
    _loadedForKey = 'customer:$customerId';
    await _load(() => OrderService.fetchCustomerOrders(customerId));
  }

  Future<void> loadVendorOrders(String vendorId) async {
    _loadedForKey = 'vendor:$vendorId';
    await _load(() => OrderService.fetchVendorOrders(vendorId));
  }

  Future<void> _load(Future<List<OrderModel>> Function() fetch) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      final list = await fetch();
      _orders
        ..clear()
        ..addAll(list);
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addPosSale({
    required String saleId,
    required String vendorId,
    required String vendorName,
    required List<CartItemModel> items,
    required double totalPkr,
    required double deliveryFee,
  }) {
    final lineItems = items
        .map(
          (i) => OrderLineItem(
            name: i.product.name,
            quantity: i.quantity,
            unitPricePkr: i.product.pricePkr,
            emoji: i.product.imageEmoji,
          ),
        )
        .toList();

    _orders.insert(
      0,
      OrderModel(
        id: saleId.replaceFirst('#', ''),
        vendorId: vendorId,
        customerName: 'Walk-in Customer',
        customerCity: 'Lahore',
        address: 'In-store pickup',
        phone: '+92 300 0000000',
        vendorName: vendorName,
        amountPkr: totalPkr,
        deliveryFee: deliveryFee,
        status: OrderStatus.delivered,
        createdAt: DateTime.now(),
        items: lineItems,
        productNames: lineItems.map((e) => e.name).toList(),
      ),
    );
    notifyListeners();
  }

  Future<String?> placeCustomerCheckout({
    required String customerName,
    required String phone,
    required String address,
    required String city,
    required String paymentMethod,
    required Map<String, List<CartItemModel>> itemsByVendor,
    required double deliveryFeeTotal,
    required double discountTotal,
  }) async {
    final customerId = supabase.auth.currentUser?.id;
    if (customerId == null) {
      _lastError = 'Please sign in to place an order';
      notifyListeners();
      return null;
    }

    try {
      final orderId = await OrderService.placeCheckout(
        customerId: customerId,
        customerName: customerName,
        phone: phone,
        address: address,
        city: city,
        paymentMethod: paymentMethod,
        itemsByVendor: itemsByVendor,
        deliveryFeeTotal: deliveryFeeTotal,
        discountTotal: discountTotal,
      );

      _lastError = null;
      await loadCustomerOrders(customerId);
      notifyListeners();
      return orderId;
    } catch (e) {
      _lastError = CheckoutException.friendlyMessage(e);
      notifyListeners();
      return null;
    }
  }

  Future<String?> updateStatus(String orderId, OrderStatus status) async {
    try {
      final updated = await OrderService.updateOrderStatus(
        orderId: orderId,
        status: status.dbValue,
      );
      _replaceOrder(updated);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> advanceStatus(String orderId) async {
    final order = orderById(orderId);
    if (order == null) return 'Order not found';
    final next = order.status.next;
    if (next == null) return null;
    return updateStatus(orderId, next);
  }

  Future<String?> assignCourier(
    String orderId,
    String courier,
    String trackingId,
  ) async {
    final order = orderById(orderId);
    if (order == null) return 'Order not found';

    final status = order.status == OrderStatus.processing
        ? OrderStatus.shipped
        : order.status;

    try {
      final updated = await OrderService.updateOrderStatus(
        orderId: orderId,
        status: status.dbValue,
        courier: courier,
        trackingId: trackingId,
      );
      _replaceOrder(updated);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  void _replaceOrder(OrderModel updated) {
    final index = _orders.indexWhere((o) => o.id == updated.id);
    if (index == -1) {
      _orders.insert(0, updated);
    } else {
      _orders[index] = updated;
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_loadedForKey == null) return;
    if (_loadedForKey!.startsWith('customer:')) {
      await loadCustomerOrders(_loadedForKey!.substring(9));
    } else if (_loadedForKey!.startsWith('vendor:')) {
      await loadVendorOrders(_loadedForKey!.substring(7));
    }
  }
}

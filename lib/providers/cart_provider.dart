import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  static const double deliveryFeePerVendor = 150;

  static const Map<String, double> _coupons = {
    'SAVE10': 10,
    'WELCOME20': 20,
  };

  final Map<String, CartItemModel> _items = {};
  String? _appliedCoupon;
  double _discountPercent = 0;
  bool _isLoading = false;
  String? _lastError;

  List<CartItemModel> get items => _items.values.toList();
  String? get appliedCoupon => _appliedCoupon;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  int get itemCount => _items.values.fold(0, (sum, i) => sum + i.quantity);

  double get itemsSubtotal =>
      _items.values.fold(0.0, (sum, i) => sum + i.lineTotal);

  double get deliveryFee => vendorIds.length * deliveryFeePerVendor;

  double get discountAmount => itemsSubtotal * (_discountPercent / 100);

  double get checkoutTotal =>
      (itemsSubtotal + deliveryFee - discountAmount).clamp(0, double.infinity);

  @Deprecated('Use itemsSubtotal')
  double get grandTotal => itemsSubtotal;

  Map<String, List<CartItemModel>> get itemsByVendor {
    final grouped = <String, List<CartItemModel>>{};
    for (final item in _items.values) {
      grouped.putIfAbsent(item.product.vendorId, () => []).add(item);
    }
    return grouped;
  }

  List<String> get vendorIds => itemsByVendor.keys.toList();

  bool isInCart(String productId) =>
      _items.values.any((i) => i.product.id == productId);

  double subtotalForVendor(String vendorId) {
    final items = itemsByVendor[vendorId];
    if (items == null) return 0;
    return items.fold(0.0, (sum, i) => sum + i.lineTotal);
  }

  bool applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (!_coupons.containsKey(normalized)) return false;
    _appliedCoupon = normalized;
    _discountPercent = _coupons[normalized]!;
    notifyListeners();
    return true;
  }

  void clearCoupon() {
    _appliedCoupon = null;
    _discountPercent = 0;
    notifyListeners();
  }

  Future<void> loadCart() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();

    try {
      final list = await CartService.fetchCartItems();
      _items
        ..clear()
        ..addEntries(
          list
              .where((item) => item.id != null)
              .map((item) => MapEntry(item.id!, item)),
        );
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addItem(ProductModel product, {int quantity = 1}) =>
      addProduct(product, quantity: quantity);

  Future<String?> addProduct(ProductModel product, {int quantity = 1}) async {
    if (quantity <= 0) return 'Invalid quantity';

    try {
      final existing = await CartService.findItemForProduct(product.id);
      if (existing != null) {
        final max = product.stock;
        final next = (existing.quantity + quantity).clamp(1, max > 0 ? max : 9999);
        final updated = await CartService.updateQuantity(
          cartItemId: existing.id!,
          quantity: next,
        );
        _items[updated.id!] = updated;
      } else {
        final created = await CartService.insertItem(
          productId: product.id,
          quantity: quantity.clamp(1, product.stock > 0 ? product.stock : 9999),
        );
        _items[created.id!] = created;
      }
      notifyListeners();
      return null;
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> changeQty(String key, int delta) async {
    if (!_items.containsKey(key)) return null;

    final item = _items[key]!;
    final max = item.product.stock;
    final next = item.quantity + delta;

    if (next <= 0) {
      return removeItem(key);
    }

    final clamped = next > max && max > 0 ? max : next;
    return setQuantity(key, clamped);
  }

  Future<String?> setQuantity(String key, int quantity) async {
    if (!_items.containsKey(key)) return null;

    if (quantity <= 0) {
      return removeItem(key);
    }

    final previous = _items[key]!;
    _items[key]!.quantity = quantity;
    notifyListeners();

    try {
      final updated = await CartService.updateQuantity(
        cartItemId: key,
        quantity: quantity,
      );
      _items[key] = updated;
      notifyListeners();
      return null;
    } catch (e) {
      _items[key] = previous;
      _lastError = e.toString();
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> removeItem(String key) async {
    if (!_items.containsKey(key)) return null;

    final removed = _items.remove(key);
    notifyListeners();

    try {
      await CartService.deleteItem(key);
      return null;
    } catch (e) {
      if (removed != null) _items[key] = removed;
      _lastError = e.toString();
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> clear() async {
    final backup = Map<String, CartItemModel>.from(_items);
    _items.clear();
    clearCoupon();
    notifyListeners();

    try {
      await CartService.clearCart();
      return null;
    } catch (e) {
      _items.addAll(backup);
      _lastError = e.toString();
      notifyListeners();
      return e.toString();
    }
  }
}

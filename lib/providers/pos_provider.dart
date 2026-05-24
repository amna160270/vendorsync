import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../models/cart_item_model.dart';
import '../models/enums/payment_method.dart';
import '../models/pos_sale_model.dart';
import '../models/product_model.dart';
import '../services/local_storage_service.dart';
import '../services/pos_service.dart';

export '../models/pos_sale_model.dart' show PosCheckoutResult, PosSaleRecord;

class PosProvider extends ChangeNotifier {
  PosProvider(this._storage);

  final LocalStorageService _storage;

  static const Map<String, double> _coupons = {
    'WELCOME10': 10,
    'VENDOR15': 15,
    'SAVE500': 500,
  };

  final Map<String, CartItemModel> _cart = {};
  bool _isOffline = false;
  bool _isSyncing = false;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  String? _appliedCoupon;
  double _discountPercent = 0;
  double _discountFlat = 0;
  List<PosSaleRecord> _offlineQueue = [];
  List<PosSaleRecord> _todaySales = [];
  String? _lastError;

  bool get isOffline => _isOffline;
  bool get isSyncing => _isSyncing;
  PaymentMethod get paymentMethod => _paymentMethod;
  String? get appliedCoupon => _appliedCoupon;
  String? get lastError => _lastError;
  List<CartItemModel> get cartItems => _cart.values.toList();
  int get cartCount => _cart.values.fold(0, (s, i) => s + i.quantity);
  double get subtotal => _cart.values.fold(0.0, (s, i) => s + i.lineTotal);
  double get discountAmount {
    if (_discountFlat > 0) return _discountFlat.clamp(0, subtotal);
    return subtotal * (_discountPercent / 100);
  }

  double get totalAfterDiscount =>
      (subtotal - discountAmount).clamp(0, double.infinity);

  List<PosSaleRecord> get offlineQueue => List.unmodifiable(_offlineQueue);
  List<PosSaleRecord> get todaySales => List.unmodifiable(_todaySales);
  int get pendingSyncCount => _offlineQueue.where((s) => !s.synced).length;

  double get todaySalesTotal =>
      _todaySales.fold(0.0, (sum, sale) => sum + sale.totalPkr);

  bool isInCart(String productId) =>
      _cart.values.any((i) => i.product.id == productId);

  int quantityInCart(String productId) {
    final item = _cart.values.where((i) => i.product.id == productId);
    return item.isEmpty ? 0 : item.first.quantity;
  }

  Future<void> init() async {
    await _loadOfflineQueue();
    notifyListeners();
  }

  Future<void> loadTodaySales(String vendorId) async {
    try {
      _todaySales = await PosService.fetchTodaySales(vendorId);
      _lastError = null;
    } catch (e) {
      _lastError = e.toString();
    }
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    notifyListeners();
  }

  Future<void> toggleOfflineMode() async {
    if (_isOffline) {
      _isOffline = false;
      _isSyncing = true;
      notifyListeners();
      await syncOfflineSales();
      _isSyncing = false;
    } else {
      _isOffline = true;
    }
    notifyListeners();
  }

  bool applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (!_coupons.containsKey(normalized)) return false;
    final value = _coupons[normalized]!;
    _appliedCoupon = normalized;
    if (normalized == 'SAVE500') {
      _discountFlat = value;
      _discountPercent = 0;
    } else {
      _discountPercent = value;
      _discountFlat = 0;
    }
    notifyListeners();
    return true;
  }

  void clearCoupon() {
    _appliedCoupon = null;
    _discountPercent = 0;
    _discountFlat = 0;
    notifyListeners();
  }

  void addToCart(ProductModel product) {
    if (product.stock <= 0) return;
    final key = CartItemModel(product: product).key;
    if (_cart.containsKey(key)) {
      final item = _cart[key]!;
      if (item.quantity < product.stock) item.quantity++;
    } else {
      _cart[key] = CartItemModel(product: product);
    }
    _persistDraftCart();
    notifyListeners();
  }

  void changeQty(String key, int delta) {
    if (!_cart.containsKey(key)) return;
    final item = _cart[key]!;
    final maxStock = item.product.stock;
    item.quantity += delta;
    if (item.quantity <= 0) {
      _cart.remove(key);
    } else if (item.quantity > maxStock) {
      item.quantity = maxStock;
    }
    _persistDraftCart();
    notifyListeners();
  }

  void removeFromCart(String key) {
    _cart.remove(key);
    _persistDraftCart();
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _clearCoupon();
    _persistDraftCart();
    notifyListeners();
  }

  void syncInventoryFromCatalog(List<ProductModel> catalog) {
    final byId = {for (final p in catalog) p.id: p};
    final keys = _cart.keys.toList();
    for (final key in keys) {
      final item = _cart[key]!;
      final latest = byId[item.product.id];
      if (latest == null) {
        _cart.remove(key);
        continue;
      }
      _cart[key] = CartItemModel(
        id: item.id,
        product: latest,
        quantity: item.quantity.clamp(0, latest.stock),
      );
      if (_cart[key]!.quantity <= 0) _cart.remove(key);
    }
    _persistDraftCart();
    notifyListeners();
  }

  List<CartItemModel> _itemsFromPayload(List<PosSaleLinePayload> lines, String vendorId) {
    return lines
        .map(
          (line) => CartItemModel(
            product: ProductModel(
              id: line.productId,
              vendorId: vendorId,
              vendorName: '',
              name: line.productName,
              category: 'General',
              pricePkr: line.unitPricePkr,
              stock: 9999,
            ),
            quantity: line.quantity,
          ),
        )
        .toList();
  }

  Future<PosCheckoutResult?> checkout({required String vendorId}) async {
    if (_cart.isEmpty) return null;

    final items = List<CartItemModel>.from(cartItems);
    final sub = subtotal;
    final disc = discountAmount;
    final total = totalAfterDiscount;
    final names = items.map((i) => i.product.name).toList();
    final linePayloads = items
        .map(
          (i) => PosSaleLinePayload(
            productId: i.product.id,
            productName: i.product.name,
            quantity: i.quantity,
            unitPricePkr: i.product.pricePkr,
          ),
        )
        .toList();

    final localId = 'offline-${DateTime.now().millisecondsSinceEpoch}';
    PosSaleRecord saleRecord;

    if (_isOffline) {
      saleRecord = PosSaleRecord(
        id: localId,
        subtotalPkr: sub,
        discountPkr: disc,
        totalPkr: total,
        createdAt: DateTime.now(),
        productNames: names,
        paymentMethod: _paymentMethod.label,
        synced: false,
        vendorId: vendorId,
        lineItems: linePayloads,
      );
      _offlineQueue.insert(0, saleRecord);
      await _saveOfflineQueue();
    } else {
      try {
        saleRecord = await PosService.completeSale(
          vendorId: vendorId,
          items: items,
          totalPkr: total,
          paymentMethod: _paymentMethod.label,
          subtotalPkr: sub,
          discountPkr: disc,
        );
        _todaySales.insert(0, saleRecord);
        _lastError = null;
      } catch (e) {
        _lastError = e.toString();
        notifyListeners();
        return null;
      }
    }

    _cart.clear();
    _clearCoupon();
    await _persistDraftCart();
    notifyListeners();

    return PosCheckoutResult(sale: saleRecord, items: items);
  }

  void _clearCoupon() {
    _appliedCoupon = null;
    _discountPercent = 0;
    _discountFlat = 0;
  }

  Future<void> refreshInventory() async {
    await _loadOfflineQueue();
    notifyListeners();
  }

  Future<int> syncOfflineSales() async {
    var synced = 0;
    final remaining = <PosSaleRecord>[];

    for (final sale in _offlineQueue) {
      if (sale.synced) {
        remaining.add(sale);
        continue;
      }
      if (sale.vendorId == null || sale.lineItems == null) {
        remaining.add(sale);
        continue;
      }
      try {
        final items = _itemsFromPayload(sale.lineItems!, sale.vendorId!);
        final saved = await PosService.completeSale(
          vendorId: sale.vendorId!,
          items: items,
          totalPkr: sale.totalPkr,
          paymentMethod: sale.paymentMethod,
          subtotalPkr: sale.subtotalPkr,
          discountPkr: sale.discountPkr,
        );
        _todaySales.insert(0, saved);
        synced++;
      } catch (_) {
        remaining.add(sale);
      }
    }

    _offlineQueue = remaining;
    await _saveOfflineQueue();
    notifyListeners();
    return synced;
  }

  Future<void> _loadOfflineQueue() async {
    await _storage.init();
    final raw = _storage.getJsonList(AppConstants.prefPosOfflineQueue);
    _offlineQueue = raw.map(PosSaleRecord.fromJson).toList();
  }

  Future<void> _saveOfflineQueue() async {
    await _storage.setJsonList(
      AppConstants.prefPosOfflineQueue,
      _offlineQueue.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> _persistDraftCart() async {
    await _storage.setJsonList(
      AppConstants.prefPosDraftCart,
      _cart.values
          .map(
            (i) => {
              'productId': i.product.id,
              'quantity': i.quantity,
            },
          )
          .toList(),
    );
  }
}

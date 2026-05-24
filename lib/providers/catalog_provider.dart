import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

class CatalogProvider extends ChangeNotifier {
  final List<ProductModel> _products = [];
  final Map<String, DateTime> _stockUpdatedAt = {};

  bool _isLoading = false;
  String? _lastError;
  String? _loadedVendorId;

  List<ProductModel> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  DateTime? lastUpdated(String productId) => _stockUpdatedAt[productId];

  List<ProductModel> productsForVendor(String vendorId) =>
      _products.where((p) => p.vendorId == vendorId).toList();

  List<String> get categories =>
      _products.map((p) => p.category).toSet().toList()..sort();

  ProductModel? productById(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> loadProducts({String? forVendorId}) async {
    _isLoading = true;
    _lastError = null;
    _loadedVendorId = forVendorId;
    notifyListeners();

    try {
      final list = forVendorId != null
          ? await ProductService.fetchVendorProducts(forVendorId)
          : await ProductService.fetchActiveProducts();
      _products
        ..clear()
        ..addAll(list);
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addProduct(ProductModel product) async {
    try {
      final saved = await ProductService.insertProduct(product);
      _products.insert(0, saved);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> updateProduct(ProductModel product) async {
    try {
      final saved = await ProductService.updateProduct(product);
      final index = _products.indexWhere((p) => p.id == saved.id);
      if (index != -1) {
        _products[index] = saved;
      } else {
        _products.insert(0, saved);
      }
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> deleteProduct(String productId) async {
    try {
      await ProductService.deleteProduct(productId);
      _products.removeWhere((p) => p.id == productId);
      _stockUpdatedAt.remove(productId);
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> updateStock(String productId, int newStock) async {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;

    final previous = _products[index].stock;
    _products[index] = _products[index].copyWith(stock: newStock);
    _stockUpdatedAt[productId] = DateTime.now();
    notifyListeners();

    try {
      await ProductService.updateStock(productId, newStock);
    } catch (e) {
      _products[index] = _products[index].copyWith(stock: previous);
      _lastError = e.toString();
      notifyListeners();
    }
  }

  void adjustStock(String productId, int delta) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;
    final current = _products[index];
    final next = (current.stock + delta).clamp(0, 9999);
    updateStock(productId, next);
  }

  void bulkRestock(Map<String, int> addByProductId) {
    for (final entry in addByProductId.entries) {
      if (entry.value <= 0) continue;
      adjustStock(entry.key, entry.value);
    }
  }

  double stockValueForVendor(String vendorId) {
    return productsForVendor(vendorId)
        .fold(0.0, (sum, p) => sum + p.pricePkr * p.stock);
  }

  Future<void> refresh() async {
    await loadProducts(forVendorId: _loadedVendorId);
  }
}

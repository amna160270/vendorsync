import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../services/local_storage_service.dart';
import 'analytics_provider.dart';
import 'auth_provider.dart';
import 'cart_provider.dart';
import 'catalog_provider.dart';
import 'order_provider.dart';
import 'pos_provider.dart';
import 'vendor_provider.dart';

class AppProviders {
  AppProviders._();

  static final LocalStorageService _storage = LocalStorageService();

  static List<SingleChildWidget> build() {
    return [
      Provider<LocalStorageService>.value(value: _storage),
      ChangeNotifierProvider(
        create: (_) => AuthProvider(_storage)..restoreSession(),
      ),
      ChangeNotifierProvider(create: (_) => CatalogProvider()),
      ChangeNotifierProvider(create: (_) => OrderProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(
        create: (_) => PosProvider(_storage)..init(),
      ),
      ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ChangeNotifierProvider(create: (_) => VendorProvider()),
    ];
  }
}

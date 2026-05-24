import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'core/constants/app_constants.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/analytics_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/order_provider.dart';
import 'providers/pos_provider.dart';
import 'providers/vendor_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
    SupabaseConfig.assertConfigured();
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );

    final storage = LocalStorageService();
    await storage.init();

    runApp(
      MultiProvider(
        providers: _buildProviders(storage),
        child: const VendorSyncApp(),
      ),
    );
  } catch (e, stackTrace) {
    debugPrint('VendorSync startup failed: $e');
    debugPrint('$stackTrace');

    final storage = LocalStorageService();
    try {
      await storage.init();
    } catch (_) {}

    runApp(
      MultiProvider(
        providers: _minimalProviders(storage),
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: LoginScreen(),
        ),
      ),
    );
  }
}

List<SingleChildWidget> _buildProviders(LocalStorageService storage) {
  return [
    Provider<LocalStorageService>.value(value: storage),
    ChangeNotifierProvider(
      create: (_) => AuthProvider(storage),
    ),
    ChangeNotifierProvider(
      create: (_) => CatalogProvider()..loadProducts(),
    ),
    ChangeNotifierProvider(create: (_) => OrderProvider()),
    ChangeNotifierProvider(create: (_) => CartProvider()),
    ChangeNotifierProvider(
      create: (_) => PosProvider(storage)..init(),
    ),
    ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
    ChangeNotifierProvider(
      create: (_) => VendorProvider()..loadVendors(),
    ),
  ];
}

List<SingleChildWidget> _minimalProviders(LocalStorageService storage) {
  return [
    Provider<LocalStorageService>.value(value: storage),
    ChangeNotifierProvider(create: (_) => AuthProvider(storage)),
  ];
}

class VendorSyncApp extends StatelessWidget {
  const VendorSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
      },
    );
  }
}

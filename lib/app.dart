import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/splash/splash_screen.dart';

class VendorSyncApp extends StatelessWidget {
  const VendorSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VendorSync',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
      },
      onGenerateRoute: (settings) {
        // Role-specific and feature routes are wired screen-by-screen.
        return null;
      },
    );
  }
}

/// Call after splash to navigate based on restored auth session.
class AppNavigator {
  AppNavigator._();

  static void goToRoleHome(BuildContext context) {
    final auth = context.read<AuthProvider>();
    // Navigation targets are set when each role shell is built.
    if (!auth.isAuthenticated) return;
  }
}

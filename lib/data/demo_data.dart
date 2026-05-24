import '../models/dashboard_stat.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import 'seed/pakistani_seed_data.dart';

/// Backward-compatible facade for screens not yet migrated to providers.
@Deprecated('Use PakistaniSeedData or providers instead')
class DemoData {
  static List<DashboardStat> get dashboardStats =>
      PakistaniSeedData.vendorDashboardStats(128000);

  static List<ProductModel> get products => PakistaniSeedData.products;

  static List<OrderModel> get orders => PakistaniSeedData.orders();

  static List<DashboardStat> get dashboardStatsLegacy => dashboardStats;
}

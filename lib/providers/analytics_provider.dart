import 'package:flutter/foundation.dart';

import '../data/seed/analytics_seed_data.dart';
import '../models/analytics_point.dart';
import '../models/enums/analytics_date_range.dart';
import '../models/top_product_stat.dart';
import '../models/vendor_performance.dart';

class AnalyticsProvider extends ChangeNotifier {
  AnalyticsDateRange _range = AnalyticsDateRange.week;
  bool _isLoading = false;

  List<AnalyticsPoint> _revenueTrend = [];
  List<AnalyticsPoint> _dailyOrders = [];
  List<AnalyticsPoint> _categoryShare = [];
  List<TopProductStat> _topProducts = [];
  VendorPerformance _vendorPerformance = AnalyticsSeedData.vendorPerformance;

  AnalyticsDateRange get range => _range;
  bool get isLoading => _isLoading;
  List<AnalyticsPoint> get revenueTrend => List.unmodifiable(_revenueTrend);
  List<AnalyticsPoint> get dailyOrders => List.unmodifiable(_dailyOrders);
  List<AnalyticsPoint> get categoryShare => List.unmodifiable(_categoryShare);
  List<TopProductStat> get topProducts => List.unmodifiable(_topProducts);
  VendorPerformance get vendorPerformance => _vendorPerformance;

  double get totalRevenue => AnalyticsSeedData.totalRevenue(_range);
  double get growthPercent => AnalyticsSeedData.growthPercent(_range);
  int get totalOrders => AnalyticsSeedData.totalOrders(_range);
  int get completedOrders => AnalyticsSeedData.completedOrders(_range);
  int get cancelledOrders => AnalyticsSeedData.cancelledOrders(_range);

  AnalyticsProvider() {
    _applyRange(_range);
  }

  Future<void> load({AnalyticsDateRange? range}) async {
    if (range != null) _range = range;
    _isLoading = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 900));
    _applyRange(_range);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() => load();

  void _applyRange(AnalyticsDateRange range) {
    _revenueTrend = List<AnalyticsPoint>.from(
      AnalyticsSeedData.revenueTrend(range),
    );
    _dailyOrders = List<AnalyticsPoint>.from(
      AnalyticsSeedData.dailyOrders(range),
    );
    _categoryShare = List<AnalyticsPoint>.from(
      AnalyticsSeedData.categoryShare,
    );
    _topProducts = List<TopProductStat>.from(
      AnalyticsSeedData.topProducts,
    );
    _vendorPerformance = AnalyticsSeedData.vendorPerformance;
  }
}

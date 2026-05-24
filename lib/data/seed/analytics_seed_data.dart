import '../../models/analytics_point.dart';
import '../../models/enums/analytics_date_range.dart';
import '../../models/top_product_stat.dart';
import '../../models/vendor_performance.dart';

class AnalyticsSeedData {
  AnalyticsSeedData._();

  static const VendorPerformance vendorPerformance = VendorPerformance(
    rating: 4.8,
    responseRate: 96,
    onTimeDelivery: 91,
    returnRate: 3.2,
  );

  static List<AnalyticsPoint> revenueTrend(AnalyticsDateRange range) {
    switch (range) {
      case AnalyticsDateRange.week:
        return const [
          AnalyticsPoint(label: 'Mon', value: 42000),
          AnalyticsPoint(label: 'Tue', value: 38000),
          AnalyticsPoint(label: 'Wed', value: 51000),
          AnalyticsPoint(label: 'Thu', value: 47000),
          AnalyticsPoint(label: 'Fri', value: 62000),
          AnalyticsPoint(label: 'Sat', value: 74000),
          AnalyticsPoint(label: 'Sun', value: 58000),
        ];
      case AnalyticsDateRange.month:
        return const [
          AnalyticsPoint(label: 'W1', value: 210000),
          AnalyticsPoint(label: 'W2', value: 245000),
          AnalyticsPoint(label: 'W3', value: 268000),
          AnalyticsPoint(label: 'W4', value: 292000),
        ];
      case AnalyticsDateRange.year:
        return const [
          AnalyticsPoint(label: 'Jan', value: 890000),
          AnalyticsPoint(label: 'Feb', value: 760000),
          AnalyticsPoint(label: 'Mar', value: 920000),
          AnalyticsPoint(label: 'Apr', value: 880000),
          AnalyticsPoint(label: 'May', value: 1010000),
          AnalyticsPoint(label: 'Jun', value: 980000),
        ];
    }
  }

  static List<AnalyticsPoint> dailyOrders(AnalyticsDateRange range) {
    switch (range) {
      case AnalyticsDateRange.week:
        return const [
          AnalyticsPoint(label: 'Mon', value: 12),
          AnalyticsPoint(label: 'Tue', value: 9),
          AnalyticsPoint(label: 'Wed', value: 15),
          AnalyticsPoint(label: 'Thu', value: 11),
          AnalyticsPoint(label: 'Fri', value: 18),
          AnalyticsPoint(label: 'Sat', value: 22),
          AnalyticsPoint(label: 'Sun', value: 16),
        ];
      case AnalyticsDateRange.month:
        return const [
          AnalyticsPoint(label: 'W1', value: 48),
          AnalyticsPoint(label: 'W2', value: 55),
          AnalyticsPoint(label: 'W3', value: 61),
          AnalyticsPoint(label: 'W4', value: 58),
        ];
      case AnalyticsDateRange.year:
        return const [
          AnalyticsPoint(label: 'Jan', value: 180),
          AnalyticsPoint(label: 'Feb', value: 165),
          AnalyticsPoint(label: 'Mar', value: 198),
          AnalyticsPoint(label: 'Apr', value: 190),
          AnalyticsPoint(label: 'May', value: 220),
          AnalyticsPoint(label: 'Jun', value: 205),
        ];
    }
  }

  static const List<AnalyticsPoint> categoryShare = [
    AnalyticsPoint(label: 'Electronics', value: 38),
    AnalyticsPoint(label: 'Fashion', value: 27),
    AnalyticsPoint(label: 'Gadgets', value: 22),
    AnalyticsPoint(label: 'Grocery', value: 13),
  ];

  static const List<TopProductStat> topProducts = [
    TopProductStat(
      rank: 1,
      emoji: '🎧',
      name: 'Wireless Earbuds Pro',
      unitsSold: 142,
      revenuePkr: 639000,
      sharePercent: 34,
    ),
    TopProductStat(
      rank: 2,
      emoji: '⌚',
      name: 'Smart Watch Series 5',
      unitsSold: 89,
      revenuePkr: 729800,
      sharePercent: 28,
    ),
    TopProductStat(
      rank: 3,
      emoji: '📱',
      name: 'Phone Accessories Kit',
      unitsSold: 76,
      revenuePkr: 228000,
      sharePercent: 18,
    ),
    TopProductStat(
      rank: 4,
      emoji: '👜',
      name: 'Premium Leather Bag',
      unitsSold: 41,
      revenuePkr: 159900,
      sharePercent: 12,
    ),
    TopProductStat(
      rank: 5,
      emoji: '📦',
      name: 'USB-C Hub',
      unitsSold: 35,
      revenuePkr: 87500,
      sharePercent: 8,
    ),
  ];

  static double totalRevenue(AnalyticsDateRange range) =>
      revenueTrend(range).fold(0, (s, p) => s + p.value);

  static double growthPercent(AnalyticsDateRange range) {
    switch (range) {
      case AnalyticsDateRange.week:
        return 18.4;
      case AnalyticsDateRange.month:
        return 22.1;
      case AnalyticsDateRange.year:
        return 15.6;
    }
  }

  static int totalOrders(AnalyticsDateRange range) =>
      dailyOrders(range).fold(0, (s, p) => s + p.value.toInt());

  static int completedOrders(AnalyticsDateRange range) =>
      (totalOrders(range) * 0.88).round();

  static int cancelledOrders(AnalyticsDateRange range) =>
      (totalOrders(range) * 0.04).round();
}

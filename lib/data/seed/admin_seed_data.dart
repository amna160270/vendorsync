import '../../models/admin_activity_model.dart';
import '../../models/analytics_point.dart';
import '../../models/payout_record_model.dart';

class AdminSeedData {
  AdminSeedData._();

  static const double platformGmvGrowthPercent = 24.6;

  /// Platform revenue — last 30 days (sampled as 10 points).
  static List<AnalyticsPoint> platformRevenue30Days() {
    return List.generate(10, (i) {
      final day = i * 3 + 1;
      final base = 280000.0 + (i * 18500) + (i % 3) * 12000;
      return AnalyticsPoint(label: 'D$day', value: base);
    });
  }

  static List<AdminActivityModel> initialActivities() {
    final now = DateTime.now();
    return [
      AdminActivityModel(
        id: 'act_1',
        type: AdminActivityType.vendorJoined,
        title: 'Glow Beauty Studio applied',
        subtitle: 'Lahore · Beauty · Pending review',
        at: now.subtract(const Duration(hours: 2)),
      ),
      AdminActivityModel(
        id: 'act_2',
        type: AdminActivityType.orderPlaced,
        title: 'Order ORD-1205 placed',
        subtitle: 'Tech Hub Lahore · PKR 12,700',
        at: now.subtract(const Duration(hours: 5)),
      ),
      AdminActivityModel(
        id: 'act_3',
        type: AdminActivityType.payoutProcessed,
        title: 'Payout processed',
        subtitle: 'Karachi Fashion House · PKR 48,200',
        at: now.subtract(const Duration(days: 1)),
      ),
      AdminActivityModel(
        id: 'act_4',
        type: AdminActivityType.orderPlaced,
        title: 'Order ORD-1202 placed',
        subtitle: 'Karachi Fashion House · PKR 3,050',
        at: now.subtract(const Duration(days: 1, hours: 4)),
      ),
      AdminActivityModel(
        id: 'act_5',
        type: AdminActivityType.vendorJoined,
        title: 'Sports Zone PK registered',
        subtitle: 'Karachi · Sports · Pending review',
        at: now.subtract(const Duration(days: 2)),
      ),
    ];
  }

  static List<PayoutRecordModel> initialPayoutHistory() {
    final now = DateTime.now();
    return [
      PayoutRecordModel(
        id: 'pay_1',
        vendorId: 'v_fashion_khi',
        vendorName: 'Karachi Fashion House',
        amountPkr: 48200,
        processedAt: now.subtract(const Duration(days: 3)),
      ),
      PayoutRecordModel(
        id: 'pay_2',
        vendorId: 'v_tech_hub',
        vendorName: 'Tech Hub Lahore',
        amountPkr: 125600,
        processedAt: now.subtract(const Duration(days: 8)),
      ),
      PayoutRecordModel(
        id: 'pay_3',
        vendorId: 'v_grocery_isb',
        vendorName: 'Capital Grocers',
        amountPkr: 31800,
        processedAt: now.subtract(const Duration(days: 14)),
      ),
    ];
  }

  static const Map<String, double> commissionByCategory = {
    'Electronics': 10,
    'Fashion': 12,
    'Grocery': 8,
    'Beauty': 14,
    'Sports': 11,
    'Books': 9,
    'Gadgets': 10,
  };
}

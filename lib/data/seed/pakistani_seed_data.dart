import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/analytics_point.dart';
import '../../models/dashboard_stat.dart';
import '../../models/enums/order_status.dart';
import '../../models/enums/user_role.dart';
import '../../models/order_line_item.dart';
import '../../models/order_model.dart';
import '../../models/product_model.dart';
import '../../models/user_model.dart';
import '../../models/enums/vendor_status.dart';
import '../../models/vendor_model.dart';

class PakistaniSeedData {
  PakistaniSeedData._();

  static const List<String> customerNames = [
    'Ayesha Khan',
    'Hina Ali',
    'Sara Ahmed',
    'Bilal Hussain',
    'Fatima Sheikh',
    'Usman Malik',
    'Zainab Raza',
    'Hamza Siddiqui',
  ];

  static const List<String> cities = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
  ];

  static const List<String> couriers = ['TCS', 'Leopards', 'BlueEx'];

  static final List<UserModel> demoUsers = [
    const UserModel(
      id: 'u_admin',
      name: 'Ahmed Raza',
      email: 'admin@vendorsync.pk',
      phone: '+92 300 1112233',
      city: 'Islamabad',
      role: UserRole.admin,
    ),
    const UserModel(
      id: 'u_vendor',
      name: 'Hassan Tariq',
      email: 'vendor@vendorsync.pk',
      phone: '+92 321 4455667',
      city: 'Lahore',
      role: UserRole.vendor,
      vendorId: 'v_tech_hub',
    ),
    const UserModel(
      id: 'u_customer',
      name: 'Ayesha Khan',
      email: 'customer@vendorsync.pk',
      phone: '+92 333 7788990',
      city: 'Karachi',
      role: UserRole.customer,
    ),
  ];

  static final List<VendorModel> vendors = [
    VendorModel(
      id: 'v_tech_hub',
      name: 'Tech Hub Lahore',
      ownerName: 'Hassan Tariq',
      city: 'Lahore',
      category: 'Electronics',
      rating: 4.8,
      logoEmoji: '💻',
      status: VendorStatus.active,
      commissionRate: 10,
      revenuePkr: 892400,
      orderCount: 248,
      walletBalancePkr: 78400,
      lastPayoutDate: DateTime.now().subtract(const Duration(days: 12)),
      joinedAt: DateTime(2023, 4, 10),
    ),
    VendorModel(
      id: 'v_fashion_khi',
      name: 'Karachi Fashion House',
      ownerName: 'Sana Mirza',
      city: 'Karachi',
      category: 'Fashion',
      rating: 4.6,
      logoEmoji: '👗',
      status: VendorStatus.active,
      commissionRate: 12,
      revenuePkr: 654200,
      orderCount: 186,
      walletBalancePkr: 52100,
      lastPayoutDate: DateTime.now().subtract(const Duration(days: 3)),
      joinedAt: DateTime(2023, 8, 22),
    ),
    VendorModel(
      id: 'v_grocery_isb',
      name: 'Capital Grocers',
      ownerName: 'Imran Qureshi',
      city: 'Islamabad',
      category: 'Grocery',
      rating: 4.9,
      logoEmoji: '🛒',
      status: VendorStatus.active,
      commissionRate: 8,
      revenuePkr: 428900,
      orderCount: 312,
      walletBalancePkr: 34600,
      lastPayoutDate: DateTime.now().subtract(const Duration(days: 18)),
      joinedAt: DateTime(2024, 1, 5),
    ),
    VendorModel(
      id: 'v_beauty_lhr',
      name: 'Glow Beauty Studio',
      ownerName: 'Nadia Hussain',
      city: 'Lahore',
      category: 'Beauty',
      rating: 4.4,
      logoEmoji: '💄',
      status: VendorStatus.pending,
      commissionRate: 14,
      revenuePkr: 0,
      orderCount: 0,
      walletBalancePkr: 0,
      joinedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    VendorModel(
      id: 'v_sports_khi',
      name: 'Sports Zone PK',
      ownerName: 'Bilal Ahmed',
      city: 'Karachi',
      category: 'Sports',
      rating: 4.2,
      logoEmoji: '⚽',
      status: VendorStatus.pending,
      commissionRate: 11,
      revenuePkr: 0,
      orderCount: 0,
      walletBalancePkr: 0,
      joinedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    VendorModel(
      id: 'v_books_isb',
      name: 'Islamabad Book Mart',
      ownerName: 'Farah Malik',
      city: 'Islamabad',
      category: 'Books',
      rating: 3.9,
      logoEmoji: '📚',
      status: VendorStatus.suspended,
      commissionRate: 9,
      revenuePkr: 12400,
      orderCount: 8,
      walletBalancePkr: 8200,
      lastPayoutDate: DateTime.now().subtract(const Duration(days: 45)),
      joinedAt: DateTime(2022, 11, 3),
    ),
  ];

  static final List<ProductModel> products = [
    const ProductModel(
      id: 'p_1',
      vendorId: 'v_tech_hub',
      vendorName: 'Tech Hub Lahore',
      name: 'Wireless Earbuds Pro',
      category: 'Electronics',
      pricePkr: 4500,
      originalPricePkr: 5500,
      stock: 34,
      imageEmoji: '🎧',
      rating: 4.7,
      reviewCount: 342,
    ),
    const ProductModel(
      id: 'p_2',
      vendorId: 'v_tech_hub',
      vendorName: 'Tech Hub Lahore',
      name: 'Smart Watch Series 5',
      category: 'Gadgets',
      pricePkr: 8200,
      stock: 18,
      imageEmoji: '⌚',
    ),
    const ProductModel(
      id: 'p_3',
      vendorId: 'v_fashion_khi',
      vendorName: 'Karachi Fashion House',
      name: 'Premium Leather Bag',
      category: 'Fashion',
      pricePkr: 3900,
      originalPricePkr: 4900,
      stock: 9,
      imageEmoji: '👜',
      rating: 4.5,
      reviewCount: 89,
    ),
    const ProductModel(
      id: 'p_4',
      vendorId: 'v_fashion_khi',
      vendorName: 'Karachi Fashion House',
      name: 'Khaddar Kurta',
      category: 'Fashion',
      pricePkr: 2800,
      stock: 42,
      imageEmoji: '👔',
    ),
    const ProductModel(
      id: 'p_5',
      vendorId: 'v_grocery_isb',
      vendorName: 'Capital Grocers',
      name: 'Basmati Rice 5kg',
      category: 'Grocery',
      pricePkr: 1650,
      stock: 120,
      imageEmoji: '🍚',
    ),
    const ProductModel(
      id: 'p_6',
      vendorId: 'v_grocery_isb',
      vendorName: 'Capital Grocers',
      name: 'Olive Oil 1L',
      category: 'Grocery',
      pricePkr: 2200,
      stock: 55,
      imageEmoji: '🫒',
    ),
    const ProductModel(
      id: 'p_7',
      vendorId: 'v_tech_hub',
      vendorName: 'Tech Hub Lahore',
      name: 'Sports Bluetooth Speaker',
      category: 'Sports',
      pricePkr: 3200,
      originalPricePkr: 4000,
      stock: 22,
      imageEmoji: '🔊',
      rating: 4.4,
      reviewCount: 56,
    ),
    const ProductModel(
      id: 'p_8',
      vendorId: 'v_fashion_khi',
      vendorName: 'Karachi Fashion House',
      name: 'Beauty Care Set',
      category: 'Beauty',
      pricePkr: 1850,
      stock: 30,
      imageEmoji: '💄',
      rating: 4.8,
      reviewCount: 201,
    ),
  ];

  static List<OrderModel> orders() => [
        _order(
          id: 'ORD-1201',
          customer: 'Ayesha Khan',
          city: 'Karachi',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.delivered,
          hoursAgo: 28,
          items: const [
            OrderLineItem(
              name: 'Wireless Earbuds Pro',
              quantity: 1,
              unitPricePkr: 4500,
              emoji: '🎧',
            ),
          ],
          deliveryFee: 250,
        ),
        _order(
          id: 'ORD-1291',
          customer: 'Ayesha Khan',
          city: 'Karachi',
          vendor: 'Karachi Fashion House',
          status: OrderStatus.shipped,
          hoursAgo: 8,
          items: const [
            OrderLineItem(
              name: 'Khaddar Kurta',
              quantity: 1,
              unitPricePkr: 2800,
              emoji: '👗',
            ),
          ],
          courier: 'TCS',
          trackingId: 'TCS-9921847',
        ),
        _order(
          id: 'ORD-1292',
          customer: 'Ayesha Khan',
          city: 'Karachi',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.processing,
          hoursAgo: 3,
          items: const [
            OrderLineItem(
              name: 'Smart Watch Series 5',
              quantity: 1,
              unitPricePkr: 8200,
              emoji: '⌚',
            ),
          ],
        ),
        _order(
          id: 'ORD-1290',
          customer: 'Ayesha Khan',
          city: 'Karachi',
          vendor: 'Capital Grocers',
          status: OrderStatus.cancelled,
          hoursAgo: 72,
          items: const [
            OrderLineItem(
              name: 'Basmati Rice 5kg',
              quantity: 2,
              unitPricePkr: 1200,
              emoji: '🍚',
            ),
          ],
        ),
        _order(
          id: 'ORD-1202',
          customer: 'Hina Ali',
          city: 'Lahore',
          vendor: 'Karachi Fashion House',
          status: OrderStatus.pending,
          hoursAgo: 2,
          items: const [
            OrderLineItem(name: 'Khaddar Kurta', quantity: 1, unitPricePkr: 2800),
          ],
        ),
        _order(
          id: 'ORD-1203',
          customer: 'Sara Ahmed',
          city: 'Islamabad',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.processing,
          minutesAgo: 45,
          items: const [
            OrderLineItem(
              name: 'Smart Watch Series 5',
              quantity: 1,
              unitPricePkr: 8200,
            ),
          ],
        ),
        _order(
          id: 'ORD-1204',
          customer: 'Bilal Hussain',
          city: 'Lahore',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.pending,
          hoursAgo: 1,
          items: const [
            OrderLineItem(
              name: 'Wireless Earbuds Pro',
              quantity: 2,
              unitPricePkr: 4500,
            ),
          ],
        ),
        _order(
          id: 'ORD-1205',
          customer: 'Fatima Sheikh',
          city: 'Rawalpindi',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.shipped,
          hoursAgo: 6,
          items: const [
            OrderLineItem(
              name: 'Smart Watch Series 5',
              quantity: 1,
              unitPricePkr: 8200,
            ),
            OrderLineItem(
              name: 'Wireless Earbuds Pro',
              quantity: 1,
              unitPricePkr: 4500,
            ),
          ],
          courier: 'TCS',
          trackingId: 'TCS-8829104',
        ),
        _order(
          id: 'ORD-1206',
          customer: 'Usman Malik',
          city: 'Faisalabad',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.shipped,
          hoursAgo: 12,
          items: const [
            OrderLineItem(
              name: 'Wireless Earbuds Pro',
              quantity: 1,
              unitPricePkr: 4500,
            ),
          ],
          courier: 'Leopards',
          trackingId: 'LPR-4412098',
        ),
        _order(
          id: 'ORD-1207',
          customer: 'Zainab Raza',
          city: 'Multan',
          vendor: 'Tech Hub Lahore',
          status: OrderStatus.cancelled,
          hoursAgo: 48,
          items: const [
            OrderLineItem(
              name: 'Smart Watch Series 5',
              quantity: 1,
              unitPricePkr: 8200,
            ),
          ],
        ),
      ];

  static OrderModel _order({
    required String id,
    required String customer,
    required String city,
    required String vendor,
    required OrderStatus status,
    required List<OrderLineItem> items,
    int hoursAgo = 0,
    int minutesAgo = 0,
    double deliveryFee = 200,
    String? courier,
    String? trackingId,
  }) {
    final subtotal = items.fold<double>(0, (s, i) => s + i.lineTotal);
    final total = subtotal + deliveryFee;
    final createdAt = DateTime.now()
        .subtract(Duration(hours: hoursAgo, minutes: minutesAgo));

    return OrderModel(
      id: id,
      vendorId: 'seed_${vendor.hashCode.abs()}',
      customerName: customer,
      customerCity: city,
      address: 'House 42, Block C, $city',
      phone: '+92 3${id.hashCode.abs() % 10}0 ${1000000 + id.hashCode.abs() % 8999999}',
      vendorName: vendor,
      amountPkr: total,
      deliveryFee: deliveryFee,
      status: status,
      createdAt: createdAt,
      items: items,
      productNames: items.map((e) => e.name).toList(),
      courier: courier,
      trackingId: trackingId,
    );
  }

  static List<DashboardStat> vendorDashboardStats(double revenue) => [
        DashboardStat(
          title: 'Revenue',
          value: CurrencyUtils.formatCompact(revenue),
          change: '+18%',
          icon: Icons.trending_up_rounded,
          color: AppColors.primary,
        ),
        const DashboardStat(
          title: 'Orders',
          value: '687',
          change: '+12%',
          icon: Icons.shopping_bag_rounded,
          color: AppColors.warning,
        ),
        const DashboardStat(
          title: 'Products',
          value: '142',
          change: '+8%',
          icon: Icons.inventory_2_rounded,
          color: AppColors.info,
        ),
        DashboardStat(
          title: 'Payout',
          value: CurrencyUtils.formatCompact(revenue * 0.59),
          change: '+5%',
          icon: Icons.payments_rounded,
          color: AppColors.purple,
        ),
      ];

  static const List<AnalyticsPoint> weeklyRevenue = [
    AnalyticsPoint(label: 'Mon', value: 42000),
    AnalyticsPoint(label: 'Tue', value: 38000),
    AnalyticsPoint(label: 'Wed', value: 51000),
    AnalyticsPoint(label: 'Thu', value: 47000),
    AnalyticsPoint(label: 'Fri', value: 62000),
    AnalyticsPoint(label: 'Sat', value: 74000),
    AnalyticsPoint(label: 'Sun', value: 58000),
  ];

  static const List<AnalyticsPoint> categoryShare = [
    AnalyticsPoint(label: 'Electronics', value: 38),
    AnalyticsPoint(label: 'Fashion', value: 27),
    AnalyticsPoint(label: 'Grocery', value: 22),
    AnalyticsPoint(label: 'Other', value: 13),
  ];
}

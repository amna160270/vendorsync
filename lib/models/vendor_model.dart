import 'enums/vendor_status.dart';

class VendorModel {
  final String id;
  final String name;
  final String ownerName;
  final String city;
  final String category;
  final double rating;
  final VendorStatus status;
  final String logoEmoji;
  final double commissionRate;
  final double revenuePkr;
  final int orderCount;
  final double walletBalancePkr;
  final DateTime? lastPayoutDate;
  final DateTime joinedAt;

  VendorModel({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.city,
    required this.category,
    required this.rating,
    this.status = VendorStatus.active,
    this.logoEmoji = '🏪',
    this.commissionRate = 12,
    this.revenuePkr = 0,
    this.orderCount = 0,
    this.walletBalancePkr = 0,
    this.lastPayoutDate,
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime(2024, 6, 1);

  bool get isActive => status == VendorStatus.active;

  factory VendorModel.fromJson(Map<String, dynamic> json) {
    final profile = json['profiles'];
    String? ownerName;
    if (profile is Map) {
      ownerName = profile['full_name'] as String?;
    }

    DateTime joinedAt = DateTime.now();
    final createdAt = json['created_at'];
    if (createdAt is String) {
      joinedAt = DateTime.tryParse(createdAt) ?? joinedAt;
    }

    final category = (json['category'] as String?)?.trim() ?? 'General';

    return VendorModel(
      id: json['id'] as String,
      name: (json['shop_name'] as String?)?.trim() ?? 'Shop',
      ownerName: ownerName?.trim().isNotEmpty == true ? ownerName! : 'Vendor',
      city: 'Pakistan',
      category: category,
      rating: 4.6,
      status: VendorStatusX.fromString(json['status'] as String?),
      logoEmoji: _emojiForCategory(category),
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 12,
      revenuePkr: 0,
      orderCount: 0,
      walletBalancePkr: (json['wallet_balance'] as num?)?.toDouble() ?? 0,
      joinedAt: joinedAt,
    );
  }

  static String _emojiForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return '📱';
      case 'fashion':
        return '👗';
      case 'gadgets':
        return '🎧';
      case 'food':
        return '🍕';
      default:
        return '🏪';
    }
  }

  VendorModel copyWith({
    String? name,
    String? ownerName,
    String? city,
    String? category,
    double? rating,
    VendorStatus? status,
    String? logoEmoji,
    double? commissionRate,
    double? revenuePkr,
    int? orderCount,
    double? walletBalancePkr,
    DateTime? lastPayoutDate,
    bool clearLastPayout = false,
  }) {
    return VendorModel(
      id: id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      city: city ?? this.city,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      status: status ?? this.status,
      logoEmoji: logoEmoji ?? this.logoEmoji,
      commissionRate: commissionRate ?? this.commissionRate,
      revenuePkr: revenuePkr ?? this.revenuePkr,
      orderCount: orderCount ?? this.orderCount,
      walletBalancePkr: walletBalancePkr ?? this.walletBalancePkr,
      lastPayoutDate:
          clearLastPayout ? null : (lastPayoutDate ?? this.lastPayoutDate),
      joinedAt: joinedAt,
    );
  }
}

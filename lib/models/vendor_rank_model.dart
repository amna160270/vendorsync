import 'enums/vendor_status.dart';

class VendorRankModel {
  final int rank;
  final String vendorId;
  final String shopName;
  final String logoEmoji;
  final double revenuePkr;
  final int orderCount;
  final VendorStatus status;

  const VendorRankModel({
    required this.rank,
    required this.vendorId,
    required this.shopName,
    required this.logoEmoji,
    required this.revenuePkr,
    required this.orderCount,
    required this.status,
  });
}

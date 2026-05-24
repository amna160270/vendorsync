import 'cart_item_model.dart';

class PosSaleLinePayload {
  const PosSaleLinePayload({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPricePkr,
  });

  final String productId;
  final String productName;
  final int quantity;
  final double unitPricePkr;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'unitPricePkr': unitPricePkr,
      };

  factory PosSaleLinePayload.fromJson(Map<String, dynamic> json) {
    return PosSaleLinePayload(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPricePkr: (json['unitPricePkr'] as num).toDouble(),
    );
  }
}

class PosSaleRecord {
  final String id;
  final double subtotalPkr;
  final double discountPkr;
  final double totalPkr;
  final DateTime createdAt;
  final List<String> productNames;
  final String paymentMethod;
  final bool synced;
  final String? vendorId;
  final List<PosSaleLinePayload>? lineItems;

  const PosSaleRecord({
    required this.id,
    required this.subtotalPkr,
    required this.discountPkr,
    required this.totalPkr,
    required this.createdAt,
    required this.productNames,
    required this.paymentMethod,
    this.synced = true,
    this.vendorId,
    this.lineItems,
  });

  String get displayId {
    final clean = id.replaceAll('-', '');
    if (clean.length >= 8) {
      return '#${clean.substring(0, 8).toUpperCase()}';
    }
    return id.startsWith('#') ? id : '#$id';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subtotalPkr': subtotalPkr,
        'discountPkr': discountPkr,
        'totalPkr': totalPkr,
        'createdAt': createdAt.toIso8601String(),
        'productNames': productNames,
        'paymentMethod': paymentMethod,
        'synced': synced,
        'vendorId': vendorId,
        'lineItems': lineItems?.map((e) => e.toJson()).toList(),
      };

  factory PosSaleRecord.fromJson(Map<String, dynamic> json) {
    final total = (json['totalPkr'] as num?)?.toDouble() ?? 0.0;
    final linesRaw = json['lineItems'] as List?;
    return PosSaleRecord(
      id: json['id'] as String,
      subtotalPkr: (json['subtotalPkr'] as num?)?.toDouble() ?? total,
      discountPkr: (json['discountPkr'] as num?)?.toDouble() ?? 0,
      totalPkr: total,
      createdAt: DateTime.parse(json['createdAt'] as String),
      productNames: (json['productNames'] as List).cast<String>(),
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
      synced: json['synced'] as bool? ?? true,
      vendorId: json['vendorId'] as String?,
      lineItems: linesRaw
          ?.map((e) => PosSaleLinePayload.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class PosCheckoutResult {
  final PosSaleRecord sale;
  final List<CartItemModel> items;

  const PosCheckoutResult({required this.sale, required this.items});
}

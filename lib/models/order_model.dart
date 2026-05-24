import 'enums/order_status.dart';
import 'order_line_item.dart';

class OrderModel {
  final String id;
  final String? customerId;
  final String vendorId;
  final String customerName;
  final String customerCity;
  final String address;
  final String phone;
  final String vendorName;
  final double amountPkr;
  final double deliveryFee;
  final OrderStatus status;
  final DateTime createdAt;
  final List<OrderLineItem> items;
  final List<String> productNames;
  final String? courier;
  final String? trackingId;
  final String paymentMethod;

  const OrderModel({
    required this.id,
    required this.vendorId,
    required this.customerName,
    required this.customerCity,
    required this.address,
    required this.phone,
    required this.vendorName,
    required this.amountPkr,
    required this.status,
    required this.createdAt,
    this.customerId,
    this.items = const [],
    this.productNames = const [],
    this.deliveryFee = 200,
    this.courier,
    this.trackingId,
    this.paymentMethod = 'cod',
  });

  String get displayId {
    final clean = id.replaceAll('-', '');
    if (clean.length >= 8) {
      return '#${clean.substring(0, 8).toUpperCase()}';
    }
    return id.startsWith('#') ? id : '#$id';
  }

  double get subtotal =>
      items.isEmpty ? amountPkr - deliveryFee : items.fold(0, (s, i) => s + i.lineTotal);

  List<String> get previewProductNames =>
      productNames.isNotEmpty ? productNames : items.map((i) => i.name).toList();

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final vendor = json['vendors'];
    String vendorName = 'Vendor';
    if (vendor is Map<String, dynamic>) {
      vendorName = vendor['shop_name'] as String? ?? vendorName;
    }

    final itemsJson = json['order_items'] as List? ?? [];
    final items = itemsJson
        .map((e) => OrderLineItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    DateTime createdAt = DateTime.now();
    final createdRaw = json['created_at'];
    if (createdRaw is String) {
      createdAt = DateTime.tryParse(createdRaw) ?? createdAt;
    }

    return OrderModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String?,
      vendorId: json['vendor_id'] as String,
      customerName: json['shipping_name'] as String? ?? '',
      customerCity: json['shipping_city'] as String? ?? '',
      address: json['shipping_address'] as String? ?? '',
      phone: json['shipping_phone'] as String? ?? '',
      vendorName: vendorName,
      amountPkr: (json['total'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0,
      status: OrderStatus.fromString(json['status'] as String?),
      createdAt: createdAt,
      items: items,
      productNames: items.map((i) => i.name).toList(),
      courier: json['courier'] as String?,
      trackingId: json['tracking_id'] as String?,
      paymentMethod: json['payment_method'] as String? ?? 'cod',
    );
  }

  OrderModel copyWith({
    OrderStatus? status,
    String? courier,
    String? trackingId,
    double? amountPkr,
  }) {
    return OrderModel(
      id: id,
      customerId: customerId,
      vendorId: vendorId,
      customerName: customerName,
      customerCity: customerCity,
      address: address,
      phone: phone,
      vendorName: vendorName,
      amountPkr: amountPkr ?? this.amountPkr,
      deliveryFee: deliveryFee,
      status: status ?? this.status,
      createdAt: createdAt,
      items: items,
      productNames: productNames,
      courier: courier ?? this.courier,
      trackingId: trackingId ?? this.trackingId,
      paymentMethod: paymentMethod,
    );
  }
}

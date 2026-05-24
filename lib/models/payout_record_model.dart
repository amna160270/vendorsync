class PayoutRecordModel {
  final String id;
  final String vendorId;
  final String vendorName;
  final double amountPkr;
  final DateTime processedAt;
  final bool isProcessed;

  const PayoutRecordModel({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.amountPkr,
    required this.processedAt,
    this.isProcessed = true,
  });
}

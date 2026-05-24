enum AdminActivityType {
  vendorJoined,
  orderPlaced,
  payoutProcessed,
}

class AdminActivityModel {
  final String id;
  final AdminActivityType type;
  final String title;
  final String subtitle;
  final DateTime at;

  const AdminActivityModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.at,
  });
}

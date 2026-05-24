enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled;

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get dbValue => name;

  OrderStatus? get next {
    switch (this) {
      case OrderStatus.pending:
        return OrderStatus.processing;
      case OrderStatus.processing:
        return OrderStatus.shipped;
      case OrderStatus.shipped:
        return OrderStatus.delivered;
      case OrderStatus.delivered:
      case OrderStatus.cancelled:
        return null;
    }
  }

  static OrderStatus fromString(String? value) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => OrderStatus.pending,
    );
  }

  static OrderStatus? fromFilterLabel(String label) {
    if (label == 'All') return null;
    for (final status in OrderStatus.values) {
      if (status.label == label) return status;
    }
    return null;
  }

  bool matchesCustomerFilter(String filter) {
    switch (filter) {
      case 'All':
        return true;
      case 'Active':
        return this == OrderStatus.pending ||
            this == OrderStatus.processing ||
            this == OrderStatus.shipped;
      case 'Delivered':
        return this == OrderStatus.delivered;
      case 'Cancelled':
        return this == OrderStatus.cancelled;
      default:
        return true;
    }
  }
}

enum VendorStatus {
  active,
  pending,
  suspended,
}

extension VendorStatusX on VendorStatus {
  static VendorStatus fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'active':
        return VendorStatus.active;
      case 'suspended':
        return VendorStatus.suspended;
      case 'pending':
      default:
        return VendorStatus.pending;
    }
  }

  String get label {
    switch (this) {
      case VendorStatus.active:
        return 'Active';
      case VendorStatus.pending:
        return 'Pending';
      case VendorStatus.suspended:
        return 'Suspended';
    }
  }
}

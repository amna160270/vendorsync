enum UserRole {
  admin,
  vendor,
  customer;

  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.vendor:
        return 'Vendor';
      case UserRole.customer:
        return 'Customer';
    }
  }

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (r) => r.name == value,
      orElse: () => UserRole.customer,
    );
  }
}

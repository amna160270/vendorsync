import 'enums/user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final UserRole role;
  final String? vendorId;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.role,
    this.vendorId,
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
    UserRole? role,
    String? vendorId,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      role: role ?? this.role,
      vendorId: vendorId ?? this.vendorId,
    );
  }
}

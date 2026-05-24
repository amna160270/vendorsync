import 'package:flutter/material.dart';

import '../../models/enums/user_role.dart';
import '../../screens/admin/admin_main_screen.dart';
import '../../screens/customer/customer_main_screen.dart';
import '../../screens/vendor/vendor_main_screen.dart';

Widget homeScreenForRole(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return const AdminMainScreen();
    case UserRole.vendor:
      return const VendorMainScreen();
    case UserRole.customer:
      return const CustomerMainScreen();
  }
}

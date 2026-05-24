import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Icon + color mapping (replaces emoji placeholders app-wide).
class VisualAssets {
  VisualAssets._();

  static IconData iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return Icons.devices_rounded;
      case 'fashion':
        return Icons.checkroom_rounded;
      case 'grocery':
      case 'food':
        return Icons.shopping_basket_rounded;
      case 'beauty':
        return Icons.spa_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'gadgets':
        return Icons.watch_rounded;
      case 'books':
        return Icons.menu_book_rounded;
      case 'home':
        return Icons.home_rounded;
      default:
        return Icons.inventory_2_rounded;
    }
  }

  static Color colorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'electronics':
        return AppColors.info;
      case 'fashion':
        return AppColors.purple;
      case 'grocery':
      case 'food':
        return AppColors.warning;
      case 'beauty':
        return const Color(0xFFEC4899);
      case 'sports':
        return AppColors.primary;
      case 'gadgets':
        return AppColors.darkText;
      case 'books':
        return const Color(0xFF8B5CF6);
      case 'home':
        return const Color(0xFF0EA5E9);
      default:
        return AppColors.mutedText;
    }
  }

  static IconData bannerIcon(int index) {
    const icons = [
      Icons.local_offer_rounded,
      Icons.local_shipping_rounded,
      Icons.storefront_rounded,
    ];
    return icons[index % icons.length];
  }
}

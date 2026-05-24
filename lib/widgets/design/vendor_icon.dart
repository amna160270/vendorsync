import 'package:flutter/material.dart';

import '../../core/utils/visual_assets.dart';
import '../../models/vendor_model.dart';
import 'icon_container.dart';

class VendorIcon extends StatelessWidget {
  const VendorIcon({super.key, required this.vendor, this.size = 48});

  final VendorModel vendor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconContainer(
      icon: VisualAssets.iconForCategory(vendor.category),
      color: VisualAssets.colorForCategory(vendor.category),
      size: size,
    );
  }
}

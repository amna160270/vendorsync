import 'package:flutter/material.dart';

import '../../core/theme/app_decorations.dart';

/// Colored icon tile — standard replacement for product/vendor emojis.
class IconContainer extends StatelessWidget {
  const IconContainer({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
    this.iconSize,
    this.borderRadius = 14,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double? iconSize;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final iSize = iconSize ?? size * 0.48;
    return AnimatedContainer(
      duration: AppDecorations.anim,
      curve: AppDecorations.animCurve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: color.withValues(alpha: 0.22), width: 0.5),
      ),
      child: Icon(icon, color: color, size: iSize),
    );
  }
}

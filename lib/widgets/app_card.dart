import 'package:flutter/material.dart';

import '../core/theme/app_decorations.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = AppDecorations.cardRadius,
    this.color,
    this.glass = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final bool glass;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = AnimatedContainer(
      duration: AppDecorations.anim,
      curve: AppDecorations.animCurve,
      padding: padding,
      decoration: AppDecorations.card(
        color: color,
        radius: radius,
        glass: glass,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/utils/visual_assets.dart';
import '../../models/product_model.dart';
import 'icon_container.dart';

class ProductIcon extends StatelessWidget {
  const ProductIcon({
    super.key,
    required this.product,
    this.size = 48,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final ProductModel product;
  final double size;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  double get _w => width ?? size;
  double get _h => height ?? size;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(_w * 0.28);

    if (product.hasNetworkImage) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.network(
          product.imageUrl!,
          width: _w,
          height: _h,
          fit: fit,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return SizedBox(
              width: _w,
              height: _h,
              child: Center(
                child: CircularProgressIndicator(
                  value: progress.expectedTotalBytes != null
                      ? progress.cumulativeBytesLoaded /
                          progress.expectedTotalBytes!
                      : null,
                  strokeWidth: 2,
                ),
              ),
            );
          },
          errorBuilder: (_, __, ___) => _fallback(radius),
        ),
      );
    }

    if (product.imageUrl != null &&
        product.imageUrl!.isNotEmpty &&
        !product.imageUrl!.startsWith('http')) {
      return SizedBox(
        width: _w,
        height: _h,
        child: Center(
          child: Text(
            product.imageUrl!,
            style: TextStyle(fontSize: _w * 0.45),
          ),
        ),
      );
    }

    return _fallback(radius);
  }

  Widget _fallback(BorderRadius radius) {
    return ClipRRect(
      borderRadius: radius,
      child: IconContainer(
        icon: VisualAssets.iconForCategory(product.category),
        color: VisualAssets.colorForCategory(product.category),
        size: _w < _h ? _w : _h,
      ),
    );
  }
}

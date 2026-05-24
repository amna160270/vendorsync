import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/visual_assets.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/design/product_icon.dart';
import 'product_detail_screen.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final cartCount = context.watch<CartProvider>().itemCount;
    final catalog = context.watch<CatalogProvider>();
    final products = catalog.products.take(10).toList();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => catalog.loadProducts(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Text(
            'Assalam-o-Alaikum,',
            style: GoogleFonts.inter(color: AppColors.mutedText),
          ),
          Text(
            user?.name ?? 'Customer',
            style: GoogleFonts.inter(
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Shop from top Pakistani vendors 🇵🇰',
            style: GoogleFonts.inter(color: AppColors.mutedText),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF16C784), Color(0xFF0EA66B)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ramadan Sale',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Up to 40% off — Lahore & Karachi',
                        style: GoogleFonts.inter(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.card_giftcard_rounded,
                    size: 48, color: Colors.white.withValues(alpha: 0.9)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _quickStat('Cart', '$cartCount items', Icons.shopping_cart_rounded),
              const SizedBox(width: 12),
              _quickStat('City', user?.city ?? 'Pakistan', Icons.location_on_rounded),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Popular products',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              if (catalog.isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (catalog.lastError != null && products.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Could not load products. Pull to refresh.',
                style: GoogleFonts.inter(color: AppColors.mutedText),
              ),
            )
          else if (products.isEmpty && !catalog.isLoading)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'No products yet. Check Browse tab soon!',
                style: GoogleFonts.inter(color: AppColors.mutedText),
              ),
            )
          else
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: products.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _HomeProductCard(
                  product: products[i],
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) =>
                          ProductDetailScreen(productId: products[i].id),
                      transitionsBuilder: (_, animation, __, child) =>
                          FadeTransition(opacity: animation, child: child),
                      transitionDuration: AppDecorations.anim,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'Quick tip',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Use Browse tab to explore multi-vendor marketplace. Your cart groups items by vendor for easy checkout.',
              style: GoogleFonts.inter(
                color: AppColors.mutedText,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 10),
            Text(value,
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800, fontSize: 15)),
            Text(label,
                style: GoogleFonts.inter(
                    fontSize: 12, color: AppColors.mutedText)),
          ],
        ),
      ),
    );
  }
}

class _HomeProductCard extends StatelessWidget {
  const _HomeProductCard({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = VisualAssets.colorForCategory(product.category);
    final out = product.stock <= 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: out ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 160,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ProductIcon(
                  product: product,
                  width: double.infinity,
                  height: 100,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                product.vendorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.mutedText,
                ),
              ),
              const Spacer(),
              Text(
                product.priceLabel,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  color: color,
                  fontSize: 14,
                ),
              ),
              if (out)
                Text(
                  'Out of stock',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

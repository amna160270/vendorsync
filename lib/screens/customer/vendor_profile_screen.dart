import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/design/product_icon.dart';
import '../../widgets/design/vendor_icon.dart';
import '../../models/vendor_model.dart';
import '../../providers/catalog_provider.dart';
import 'product_detail_screen.dart';

class VendorProfileScreen extends StatelessWidget {
  const VendorProfileScreen({super.key, required this.vendor});

  final VendorModel vendor;

  @override
  Widget build(BuildContext context) {
    final products =
        context.watch<CatalogProvider>().productsForVendor(vendor.id);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(vendor.name, style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                VendorIcon(vendor: vendor, size: 56),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vendor.name,
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.w800, fontSize: 18)),
                      Text('${vendor.category} · ${vendor.city}',
                          style: GoogleFonts.inter(color: AppColors.mutedText)),
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            return Icon(
                              i < vendor.rating.floor()
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.warning,
                              size: 18,
                            );
                          }),
                          Text(' ${vendor.rating}',
                              style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ],
                  ),
                ),
                if (vendor.isActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Active',
                      style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Products (${products.length})',
            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 12),
          ...products.map(
            (p) => ListTile(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(productId: p.id),
                ),
              ),
              leading: ProductIcon(product: p, size: 40),
              title: Text(p.name, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              trailing: Text(p.priceLabel,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
          ),
        ],
      ),
    );
  }
}

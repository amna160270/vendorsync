import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/cart_item_model.dart';
import '../../providers/pos_provider.dart';

class PosReceiptBottomSheet extends StatelessWidget {
  const PosReceiptBottomSheet({
    super.key,
    required this.sale,
    required this.items,
    required this.onNewSale,
  });

  final PosSaleRecord sale;
  final List<CartItemModel> items;
  final VoidCallback onNewSale;

  static Future<void> show(
    BuildContext context, {
    required PosSaleRecord sale,
    required List<CartItemModel> items,
    required VoidCallback onNewSale,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      builder: (_) => PosReceiptBottomSheet(
        sale: sale,
        items: items,
        onNewSale: onNewSale,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd MMM yyyy').format(sale.createdAt);
    final time = DateFormat('hh:mm a').format(sale.createdAt);

    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppDecorations.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.primary,
              size: 36,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'VendorSync',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Sale Complete',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            sale.displayId,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          Text(
            '$date · $time',
            style: GoogleFonts.inter(color: AppColors.mutedText),
          ),
          const SizedBox(height: 20),
          ...items.map(
            (i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${i.quantity}x ${i.product.name}',
                      style: GoogleFonts.inter(fontSize: 14),
                    ),
                  ),
                  Text(
                    CurrencyUtils.format(i.lineTotal),
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          if (sale.discountPkr > 0) ...[
            const Divider(height: 24),
            Row(
              children: [
                Text('Discount', style: GoogleFonts.inter()),
                const Spacer(),
                Text(
                  '-${CurrencyUtils.format(sale.discountPkr)}',
                  style: GoogleFonts.inter(color: AppColors.primary),
                ),
              ],
            ),
          ],
          const Divider(height: 24),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Paid',
                    style: GoogleFonts.inter(color: AppColors.mutedText),
                  ),
                  Text(
                    sale.paymentMethod,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                CurrencyUtils.format(sale.totalPkr),
                style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                onNewSale();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'New Sale',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

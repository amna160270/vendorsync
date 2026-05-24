import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../widgets/design/product_icon.dart';
import '../../widgets/design/vendor_icon.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/vendor_provider.dart';
import 'checkout_screen.dart';

class CustomerCartScreen extends StatefulWidget {
  const CustomerCartScreen({super.key, this.onStartShopping});

  final VoidCallback? onStartShopping;

  @override
  State<CustomerCartScreen> createState() => _CustomerCartScreenState();
}

class _CustomerCartScreenState extends State<CustomerCartScreen> {
  final _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _clearAll() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Clear cart?', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text('Remove all items from your cart?',
            style: GoogleFonts.inter(color: AppColors.mutedText)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await context.read<CartProvider>().clear();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text('Clear', style: GoogleFonts.inter(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final vendors = context.read<VendorProvider>();

    if (cart.isLoading && cart.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (cart.items.isEmpty) {
      return _EmptyCart(onStartShopping: widget.onStartShopping);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Cart',
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${cart.itemCount} items · ${cart.vendorIds.length} vendors',
                      style: GoogleFonts.inter(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _clearAll,
                child: Text(
                  'Clear All',
                  style: GoogleFonts.inter(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              ...cart.itemsByVendor.entries.map((entry) {
                final vendorId = entry.key;
                final items = entry.value;
                final vendor = vendors.vendorById(vendorId);
                final name = vendor?.name ?? items.first.product.vendorName;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.darkText,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          if (vendor != null)
                            VendorIcon(vendor: vendor, size: 40)
                          else
                            const Icon(Icons.store_rounded,
                                color: Colors.white, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${items.length} item(s)',
                                  style: GoogleFonts.inter(
                                    color: Colors.white60,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...items.map(
                      (item) => _CartItemRow(
                        itemKey: item.key,
                        product: item.product,
                        name: item.product.name,
                        price: item.product.pricePkr,
                        quantity: item.quantity,
                        maxStock: item.product.stock,
                        onRemove: () => cart.removeItem(item.key),
                        onQtyDelta: (d) => cart.changeQty(item.key, d),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16, top: 4),
                        child: Text(
                          'Subtotal: ${CurrencyUtils.format(cart.subtotalForVendor(vendorId))}',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),
        _SummaryCard(
          cart: cart,
          couponController: _couponController,
          onProceed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  onContinueShopping: widget.onStartShopping,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({
    required this.itemKey,
    required this.product,
    required this.name,
    required this.price,
    required this.quantity,
    required this.maxStock,
    required this.onRemove,
    required this.onQtyDelta,
  });

  final String itemKey;
  final ProductModel product;
  final String name;
  final double price;
  final int quantity;
  final int maxStock;
  final VoidCallback onRemove;
  final ValueChanged<int> onQtyDelta;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(itemKey),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: AppDecorations.card(radius: 16),
        child: Row(
          children: [
            ProductIcon(product: product, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                  Text(
                    CurrencyUtils.format(price),
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                _qtyBtn(Icons.remove, () => onQtyDelta(-1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text('$quantity',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w800)),
                ),
                _qtyBtn(
                  Icons.add,
                  quantity < maxStock ? () => onQtyDelta(1) : null,
                ),
              ],
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 20),
              color: AppColors.mutedText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback? onTap) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? AppColors.border : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.cart,
    required this.couponController,
    required this.onProceed,
  });

  final CartProvider cart;
  final TextEditingController couponController;
  final VoidCallback onProceed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _line('Subtotal', CurrencyUtils.format(cart.itemsSubtotal)),
            _line(
              'Delivery (${cart.vendorIds.length} × PKR ${CartProvider.deliveryFeePerVendor.toInt()})',
              CurrencyUtils.format(cart.deliveryFee),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: couponController,
                    decoration: InputDecoration(
                      hintText: 'Coupon code',
                      isDense: true,
                      hintStyle: GoogleFonts.inter(fontSize: 13),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    final ok = cart.applyCoupon(couponController.text);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Coupon ${cart.appliedCoupon} applied'
                              : 'Invalid coupon (try SAVE10 or WELCOME20)',
                          style: GoogleFonts.inter(),
                        ),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkText,
                  ),
                  child: Text('Apply',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            if (cart.discountAmount > 0) ...[
              const SizedBox(height: 8),
              _line(
                'Discount',
                '-${CurrencyUtils.format(cart.discountAmount)}',
                valueColor: AppColors.primary,
              ),
            ],
            const Divider(height: 24),
            Row(
              children: [
                Text(
                  'Grand Total',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  CurrencyUtils.format(cart.checkoutTotal),
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: onProceed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Proceed to Checkout',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.inter(color: AppColors.mutedText)),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({this.onStartShopping});

  final VoidCallback? onStartShopping;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Your cart is empty',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Discover deals from Pakistani vendors',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: AppColors.mutedText),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onStartShopping,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Start Shopping',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

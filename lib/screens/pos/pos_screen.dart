import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../widgets/design/product_icon.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/enums/payment_method.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/pos_provider.dart';
import '../../widgets/pos/pos_receipt_bottom_sheet.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _searchController = TextEditingController();
  final _couponController = TextEditingController();
  String _searchQuery = '';
  bool _checkingOut = false;
  String _category = 'All';
  DateTime _now = DateTime.now();
  Timer? _clockTimer;
  final Set<String> _highlighted = {};

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final catalog = context.read<CatalogProvider>();
      final pos = context.read<PosProvider>();
      final vendorId = auth.user?.vendorId;
      if (vendorId != null) {
        await catalog.loadProducts(forVendorId: vendorId);
        await pos.loadTodaySales(vendorId);
      }
      if (mounted) {
        pos.syncInventoryFromCatalog(catalog.products);
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _searchController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  String? _vendorId(AuthProvider auth) => auth.user?.vendorId;

  List<ProductModel> _filtered(CatalogProvider catalog, String? vendorId) {
    if (vendorId == null) return [];
    final products = catalog.productsForVendor(vendorId);
    return products.where((p) {
      final catOk = _category == 'All' || p.category == _category;
      final q = _searchQuery.toLowerCase();
      final searchOk =
          q.isEmpty || p.name.toLowerCase().contains(q);
      return catOk && searchOk;
    }).toList();
  }

  void _tapProduct(ProductModel product, PosProvider pos) {
    if (product.stock <= 0) return;
    pos.addToCart(product);
    setState(() => _highlighted.add(product.id));
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _highlighted.remove(product.id));
    });
  }

  Future<void> _checkout() async {
    final pos = context.read<PosProvider>();
    final catalog = context.read<CatalogProvider>();
    final vendorId = _vendorId(context.read<AuthProvider>());

    if (vendorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Vendor profile not linked',
            style: GoogleFonts.inter(),
          ),
        ),
      );
      return;
    }

    if (pos.cartItems.isEmpty || _checkingOut) return;

    setState(() => _checkingOut = true);
    final result = await pos.checkout(vendorId: vendorId);
    if (!mounted) return;
    setState(() => _checkingOut = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pos.lastError ?? 'Checkout failed',
            style: GoogleFonts.inter(),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    await catalog.loadProducts(forVendorId: vendorId);
    pos.syncInventoryFromCatalog(catalog.products);
    if (!pos.isOffline) {
      await pos.loadTodaySales(vendorId);
    }

    if (!mounted) return;
    await PosReceiptBottomSheet.show(
      context,
      sale: result.sale,
      items: result.items,
      onNewSale: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final pos = context.watch<PosProvider>();
    final vendorId = _vendorId(context.watch<AuthProvider>());
    final products = _filtered(catalog, vendorId);
    final cats = vendorId == null
        ? <String>[]
        : catalog
        .productsForVendor(vendorId)
        .map((p) => p.category)
        .toSet()
        .toList()
      ..sort();
    final categoryList = ['All', ...cats];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _PosHeader(
              now: _now,
              pos: pos,
              onToggleOffline: () => pos.toggleOfflineMode(),
            ),
            if (pos.isOffline)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                color: AppColors.warning.withValues(alpha: 0.15),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off_rounded,
                        size: 18, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Offline Mode — sales will sync when connected',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;
                  final productPanel = _ProductPanel(
                    products: products,
                    categories: categoryList,
                    selectedCategory: _category,
                    searchController: _searchController,
                    highlighted: _highlighted,
                    pos: pos,
                    onSearch: (v) => setState(() => _searchQuery = v),
                    onCategory: (c) => setState(() => _category = c),
                    onTapProduct: (p) => _tapProduct(p, pos),
                  );
                  final cartPanel = _CartPanel(
                    pos: pos,
                    couponController: _couponController,
                    checkingOut: _checkingOut,
                    onCheckout: _checkout,
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 3, child: productPanel),
                        Container(width: 1, color: AppColors.border),
                        SizedBox(width: 360, child: cartPanel),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      Expanded(child: productPanel),
                      SizedBox(
                        height: constraints.maxHeight * 0.42,
                        child: cartPanel,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosHeader extends StatelessWidget {
  const _PosHeader({
    required this.now,
    required this.pos,
    required this.onToggleOffline,
  });

  final DateTime now;
  final PosProvider pos;
  final VoidCallback onToggleOffline;

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, dd MMM yyyy').format(now);
    final timeStr = DateFormat('hh:mm:ss a').format(now);

    Color pillColor;
    Color pillBg;
    String pillLabel;
    if (pos.isSyncing) {
      pillColor = AppColors.warning;
      pillBg = AppColors.warning.withValues(alpha: 0.15);
      pillLabel = 'Syncing';
    } else if (pos.isOffline) {
      pillColor = AppColors.danger;
      pillBg = AppColors.danger.withValues(alpha: 0.12);
      pillLabel = 'Offline';
    } else {
      pillColor = AppColors.primary;
      pillBg = AppColors.primaryLight;
      pillLabel = 'Online';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: const BoxDecoration(
        color: AppColors.darkText,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Point of Sale',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$dateStr · $timeStr',
                  style: GoogleFonts.inter(
                    color: Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (pos.pendingSyncCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warning,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${pos.pendingSyncCount} pending',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          GestureDetector(
            onTap: onToggleOffline,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (pos.isSyncing)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: pillColor,
                      ),
                    )
                  else
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: pillColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    pillLabel,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: pillColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductPanel extends StatelessWidget {
  const _ProductPanel({
    required this.products,
    required this.categories,
    required this.selectedCategory,
    required this.searchController,
    required this.highlighted,
    required this.pos,
    required this.onSearch,
    required this.onCategory,
    required this.onTapProduct,
  });

  final List<ProductModel> products;
  final List<String> categories;
  final String selectedCategory;
  final TextEditingController searchController;
  final Set<String> highlighted;
  final PosProvider pos;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onCategory;
  final ValueChanged<ProductModel> onTapProduct;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: onSearch,
              style: GoogleFonts.inter(),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: GoogleFonts.inter(color: AppColors.mutedText),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: AppColors.primary),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) {
                final cat = categories[i];
                final selected = selectedCategory == cat;
                return GestureDetector(
                  onTap: () => onCategory(cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      cat,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.mutedText,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: products.isEmpty
                ? Center(
                    child: Text(
                      'No products',
                      style: GoogleFonts.inter(color: AppColors.mutedText),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.88,
                    ),
                    itemCount: products.length,
                    itemBuilder: (_, i) {
                      final p = products[i];
                      final out = p.stock <= 0;
                      final inCart = pos.isInCart(p.id);
                      final flash = highlighted.contains(p.id);

                      return GestureDetector(
                        onTap: out ? null : () => onTapProduct(p),
                        child: AnimatedContainer(
                          duration: AppDecorations.anim,
                          padding: const EdgeInsets.all(12),
                          decoration: AppDecorations.card(
                            color: out ? AppColors.background : Colors.white,
                            radius: 16,
                          ).copyWith(
                            border: Border.all(
                              width: flash || inCart ? 1.5 : 0.5,
                              color: flash || inCart
                                  ? AppColors.primary
                                  : AppDecorations.cardBorder,
                            ),
                            boxShadow: inCart
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : AppDecorations.cardShadow,
                          ),
                          child: Opacity(
                            opacity: out ? 0.45 : 1,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    ProductIcon(product: p, size: 48),
                                    if (pos.quantityInCart(p.id) > 0)
                                      Positioned(
                                        right: -8,
                                        top: -8,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: AppColors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${pos.quantityInCart(p.id)}',
                                            style: GoogleFonts.inter(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  p.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  p.priceLabel,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  out ? 'Out of stock' : '${p.stock} in stock',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: p.stock < 10 && !out
                                        ? AppColors.danger
                                        : AppColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CartPanel extends StatelessWidget {
  const _CartPanel({
    required this.pos,
    required this.couponController,
    required this.checkingOut,
    required this.onCheckout,
  });

  final PosProvider pos;
  final TextEditingController couponController;
  final bool checkingOut;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final items = pos.cartItems;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(left: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Text(
                  'Current Sale',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkText,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${pos.cartCount} items',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'Tap products to add',
                      style: GoogleFonts.inter(color: AppColors.mutedText),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      final key = item.key;
                      return Dismissible(
                        key: ValueKey(key),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => pos.removeFromCart(key),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 16),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      CurrencyUtils.format(
                                        item.product.pricePkr,
                                      ),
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
                                  _qtyBtn(
                                    Icons.remove,
                                    () => pos.changeQty(key, -1),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  _qtyBtn(
                                    Icons.add,
                                    () => pos.changeQty(key, 1),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 10),
                              Text(
                                CurrencyUtils.format(item.lineTotal),
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: couponController,
                        decoration: InputDecoration(
                          hintText: 'Coupon code',
                          isDense: true,
                          hintStyle:
                              GoogleFonts.inter(color: AppColors.mutedText),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final ok = pos.applyCoupon(couponController.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'Coupon applied: ${pos.appliedCoupon}'
                                  : 'Invalid coupon',
                              style: GoogleFonts.inter(),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkText,
                      ),
                      child: Text(
                        'Apply',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                if (pos.appliedCoupon != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Applied: ${pos.appliedCoupon}',
                      style: GoogleFonts.inter(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                _priceLine('Subtotal', CurrencyUtils.format(pos.subtotal)),
                if (pos.discountAmount > 0)
                  _priceLine(
                    'Discount',
                    '-${CurrencyUtils.format(pos.discountAmount)}',
                    valueColor: AppColors.primary,
                  ),
                const Divider(height: 20),
                Row(
                  children: [
                    Text(
                      'Total',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      CurrencyUtils.format(pos.totalAfterDiscount),
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Payment method',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: PaymentMethod.values.map((m) {
                    final selected = pos.paymentMethod == m;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: m != PaymentMethod.jazzCash ? 6 : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => pos.setPaymentMethod(m),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              m.label,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : AppColors.mutedText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                if (pos.todaySales.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Today: ${pos.todaySales.length} sales · ${CurrencyUtils.format(pos.todaySalesTotal)}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed:
                        items.isEmpty || checkingOut ? null : onCheckout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.border,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: items.isEmpty
                          ? 0
                          : 4,
                      shadowColor:
                          AppColors.primary.withValues(alpha: 0.4),
                    ),
                    child: checkingOut
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'CHECKOUT',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _priceLine(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.inter(color: AppColors.mutedText)),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/pos_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/design/product_icon.dart';
import '../../widgets/inventory/restock_bottom_sheet.dart';

enum _InventorySort {
  stockLowHigh,
  stockHighLow,
  nameAZ,
  value,
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  _InventorySort _sort = _InventorySort.stockLowHigh;
  final _timeFormat = DateFormat('dd MMM · hh:mm a');

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _vendorId(AuthProvider auth) =>
      auth.user?.vendorId ?? 'v_tech_hub';

  bool _isSynced(PosProvider pos) =>
      pos.pendingSyncCount == 0 && !pos.isOffline;

  List<ProductModel> _filterAndSort(List<ProductModel> products) {
    var list = products.where((p) {
      if (_searchQuery.isEmpty) return true;
      return p.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    switch (_sort) {
      case _InventorySort.stockLowHigh:
        list.sort((a, b) => a.stock.compareTo(b.stock));
      case _InventorySort.stockHighLow:
        list.sort((a, b) => b.stock.compareTo(a.stock));
      case _InventorySort.nameAZ:
        list.sort((a, b) => a.name.compareTo(b.name));
      case _InventorySort.value:
        list.sort(
          (a, b) => (b.pricePkr * b.stock).compareTo(a.pricePkr * a.stock),
        );
    }
    return list;
  }

  Future<void> _onRefresh() async {
    final catalog = context.read<CatalogProvider>();
    final pos = context.read<PosProvider>();
    await Future.wait([
      catalog.refresh(),
      pos.refreshInventory(),
    ]);
    pos.syncInventoryFromCatalog(catalog.products);
  }

  void _adjustStock(ProductModel product, int delta) {
    final catalog = context.read<CatalogProvider>();
    catalog.adjustStock(product.id, delta);
    context.read<PosProvider>().syncInventoryFromCatalog(catalog.products);
  }

  void _openRestock(List<ProductModel> lowStock) {
    RestockBottomSheet.show(
      context,
      lowStockProducts: lowStock,
      onUpdateAll: (quantities) {
        final catalog = context.read<CatalogProvider>();
        catalog.bulkRestock(quantities);
        context.read<PosProvider>().syncInventoryFromCatalog(catalog.products);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Restocked ${quantities.length} products',
              style: GoogleFonts.inter(),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  Color _barColor(int stock) {
    if (stock == 0) return AppColors.mutedText;
    if (stock < 10) return AppColors.danger;
    if (stock < 20) return AppColors.warning;
    return AppColors.primary;
  }

  double _barProgress(int stock) {
    const cap = 50.0;
    return (stock / cap).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final pos = context.watch<PosProvider>();
    final vendorId = _vendorId(context.watch<AuthProvider>());

    final all = catalog.productsForVendor(vendorId);
    final lowStock = all.where((p) => p.stock > 0 && p.stock < 10).toList();
    final outOfStock = all.where((p) => p.stock == 0).length;
    final products = _filterAndSort(all);
    final synced = _isSynced(pos);
    final totalValue = catalog.stockValueForVendor(vendorId);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Inventory',
                              style: GoogleFonts.inter(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                          _SyncIndicator(synced: synced),
                        ],
                      ),
                      if (pos.pendingSyncCount > 0) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_upload_outlined,
                                size: 16,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${pos.pendingSyncCount} sales pending sync',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _SummaryCard(
                              label: 'Total Products',
                              value: '${all.length}',
                              color: AppColors.darkText,
                            ),
                            const SizedBox(width: 10),
                            _SummaryCard(
                              label: 'Low Stock',
                              value: '${lowStock.length}',
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 10),
                            _SummaryCard(
                              label: 'Out of Stock',
                              value: '$outOfStock',
                              color: AppColors.mutedText,
                            ),
                            const SizedBox(width: 10),
                            _SummaryCard(
                              label: 'Stock Value',
                              value: CurrencyUtils.formatCompact(totalValue),
                              color: AppColors.primary,
                              wide: true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          hintText: 'Search inventory...',
                          hintStyle:
                              GoogleFonts.inter(color: AppColors.mutedText),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primary,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Sort by',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.mutedText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _SortChip(
                                    label: 'Stock ↑',
                                    selected:
                                        _sort == _InventorySort.stockLowHigh,
                                    onTap: () => setState(
                                      () => _sort = _InventorySort.stockLowHigh,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _SortChip(
                                    label: 'Stock ↓',
                                    selected:
                                        _sort == _InventorySort.stockHighLow,
                                    onTap: () => setState(
                                      () =>
                                          _sort = _InventorySort.stockHighLow,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _SortChip(
                                    label: 'Name A-Z',
                                    selected: _sort == _InventorySort.nameAZ,
                                    onTap: () => setState(
                                      () => _sort = _InventorySort.nameAZ,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _SortChip(
                                    label: 'Value',
                                    selected: _sort == _InventorySort.value,
                                    onTap: () => setState(
                                      () => _sort = _InventorySort.value,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (lowStock.isNotEmpty)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _LowStockHeaderDelegate(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.danger.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.danger.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: AppColors.danger,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Restock Alert — ${lowStock.length} items low',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.danger,
                                    fontSize: 13,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () => _openRestock(lowStock),
                                  child: Text(
                                    'Bulk Restock',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 88,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: lowStock.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final p = lowStock[i];
                                return Container(
                                  width: 140,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ProductIcon(product: p, size: 36),
                                      const Spacer(),
                                      Text(
                                        p.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${p.stock} left',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          color: AppColors.danger,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (products.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No products found',
                      style: GoogleFonts.inter(color: AppColors.mutedText),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = products[index];
                        final updated = catalog.lastUpdated(product.id);
                        return _AnimatedStockCard(
                          key: ValueKey('${product.id}_${product.stock}'),
                          child: _StockCard(
                            product: product,
                            barColor: _barColor(product.stock),
                            barProgress: _barProgress(product.stock),
                            lastUpdated: updated != null
                                ? _timeFormat.format(updated)
                                : 'Not updated yet',
                            onMinus: product.stock > 0
                                ? () => _adjustStock(product, -1)
                                : null,
                            onPlus: () => _adjustStock(product, 1),
                          ),
                        );
                      },
                      childCount: products.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncIndicator extends StatelessWidget {
  const _SyncIndicator({required this.synced});

  final bool synced;

  @override
  Widget build(BuildContext context) {
    final color = synced ? AppColors.primary : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            synced ? 'Synced' : 'Pending sync',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    this.wide = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: wide ? 130 : 100,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.mutedText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.mutedText,
          ),
        ),
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({
    required this.product,
    required this.barColor,
    required this.barProgress,
    required this.lastUpdated,
    required this.onMinus,
    required this.onPlus,
  });

  final ProductModel product;
  final Color barColor;
  final double barProgress;
  final String lastUpdated;
  final VoidCallback? onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final outOfStock = product.stock == 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        radius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (outOfStock)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'OUT OF STOCK',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.danger,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductIcon(product: product, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.darkText.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.category,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _qtyBtn(Icons.remove_rounded, onMinus),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: child,
                        ),
                        child: Text(
                          '${product.stock}',
                          key: ValueKey(product.stock),
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: barColor,
                          ),
                        ),
                      ),
                    ),
                    _qtyBtn(Icons.add_rounded, onPlus),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: barProgress),
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  color: barColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  CurrencyUtils.format(product.pricePkr * product.stock),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: AppColors.mutedText,
                ),
                const SizedBox(width: 4),
                Text(
                  lastUpdated,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback? onTap) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 20,
            color: onTap == null ? AppColors.border : AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _AnimatedStockCard extends StatelessWidget {
  const _AnimatedStockCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        child: child,
      ),
      child: child,
    );
  }
}

class _LowStockHeaderDelegate extends SliverPersistentHeaderDelegate {
  _LowStockHeaderDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 150;

  @override
  double get maxExtent => 150;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: AppColors.background,
      elevation: overlapsContent ? 2 : 0,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _LowStockHeaderDelegate oldDelegate) =>
      oldDelegate.child != child;
}

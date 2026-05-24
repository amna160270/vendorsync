import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/pos_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/design/product_icon.dart';
import '../../widgets/products/product_form_bottom_sheet.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const _filterCategories = [
    'All',
    'Electronics',
    'Fashion',
    'Gadgets',
    'Food',
    'Other',
  ];

  String _selectedCategory = 'All';
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadVendorProducts());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadVendorProducts() {
    final vendorId = context.read<AuthProvider>().user?.vendorId;
    if (vendorId == null) return;
    context.read<CatalogProvider>().loadProducts(forVendorId: vendorId);
  }

  ({String? vendorId, String vendorName}) _vendorInfo(AuthProvider auth) {
    return (
      vendorId: auth.user?.vendorId,
      vendorName: auth.user?.name ?? 'My Shop',
    );
  }

  void _syncPos(CatalogProvider catalog) {
    context.read<PosProvider>().syncInventoryFromCatalog(catalog.products);
  }

  bool _matchesCategory(ProductModel p, String filter) {
    if (filter == 'All') return true;
    if (filter == 'Food') {
      return p.category == 'Food' || p.category == 'Grocery';
    }
    if (filter == 'Other') {
      return !_filterCategories
          .where((c) => c != 'All' && c != 'Other' && c != 'Food')
          .contains(p.category);
    }
    return p.category == filter;
  }

  List<ProductModel> _filteredProducts(CatalogProvider catalog, String vendorId) {
    return catalog.productsForVendor(vendorId).where((p) {
      final catOk = _matchesCategory(p, _selectedCategory);
      final q = _searchQuery.toLowerCase();
      final searchOk =
          q.isEmpty || p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q);
      return catOk && searchOk;
    }).toList();
  }

  Future<void> _onRefresh(CatalogProvider catalog) async {
    await catalog.refresh();
    _syncPos(catalog);
  }

  void _showAddSheet() {
    final auth = context.read<AuthProvider>();
    final vendor = _vendorInfo(auth);
    if (vendor.vendorId == null) {
      _snack('Vendor profile not linked yet. Cannot add products.', isError: true);
      return;
    }
    ProductFormBottomSheet.showAdd(
      context,
      vendorId: vendor.vendorId!,
      vendorName: vendor.vendorName,
      onSave: (product) async {
        final catalog = context.read<CatalogProvider>();
        final error = await catalog.addProduct(product);
        if (!mounted) return;
        if (error != null) {
          _snack(error, isError: true);
          return;
        }
        _syncPos(catalog);
        _snack('${product.name} added');
      },
    );
  }

  void _showEditSheet(ProductModel product) {
    ProductFormBottomSheet.showEdit(
      context,
      product: product,
      onSave: (updated) async {
        final catalog = context.read<CatalogProvider>();
        final error = await catalog.updateProduct(updated);
        if (!mounted) return;
        if (error != null) {
          _snack(error, isError: true);
          return;
        }
        _syncPos(catalog);
        _snack('${updated.name} updated');
      },
    );
  }

  void _confirmDelete(ProductModel product) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete product?', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text(
          'Remove "${product.name}" from your catalog?',
          style: GoogleFonts.inter(color: AppColors.mutedText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.inter()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteProduct(product);
            },
            child: Text(
              'Delete',
              style: GoogleFonts.inter(color: AppColors.danger, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final catalog = context.read<CatalogProvider>();
    final error = await catalog.deleteProduct(product.id);
    if (!mounted) return;
    if (error != null) {
      _snack(error, isError: true);
      return;
    }
    _syncPos(catalog);
    _snack('${product.name} deleted', isError: true);
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter()),
        backgroundColor: isError ? AppColors.danger : AppColors.darkText,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final vendor = _vendorInfo(auth);
    final vendorId = vendor.vendorId;
    final allVendorProducts =
        vendorId != null ? catalog.productsForVendor(vendorId) : <ProductModel>[];
    final products =
        vendorId != null ? _filteredProducts(catalog, vendorId) : <ProductModel>[];
    final isEmptyCatalog = allVendorProducts.isEmpty;
    final isFilterEmpty = !isEmptyCatalog && products.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VendorSync',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.mutedText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'My Products',
                          style: GoogleFonts.inter(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                    elevation: 4,
                    shadowColor: AppColors.primary.withValues(alpha: 0.4),
                    child: InkWell(
                      onTap: vendorId == null ? null : _showAddSheet,
                      borderRadius: BorderRadius.circular(16),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.add_rounded, color: Colors.white, size: 26),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  hintStyle: GoogleFonts.inter(color: AppColors.mutedText),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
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
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filterCategories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = _filterCategories[i];
                  final selected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? AppColors.primary : AppColors.border,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        cat,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? Colors.white : AppColors.mutedText,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Text(
                '${products.length} products',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedText,
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _onRefresh(catalog),
                child: products.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          _ProductsEmptyState(
                            isFilterEmpty: isFilterEmpty,
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return _AnimatedProductItem(
                            key: ValueKey(product.id),
                            child: _DismissibleProductCard(
                              product: product,
                              onSwipeDelete: () => _deleteProduct(product),
                              onEdit: () => _showEditSheet(product),
                              onDelete: () => _confirmDelete(product),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductsEmptyState extends StatelessWidget {
  const _ProductsEmptyState({required this.isFilterEmpty});

  final bool isFilterEmpty;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFilterEmpty ? Icons.search_off_rounded : Icons.inventory_2_outlined,
              size: 56,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isFilterEmpty ? 'No products found' : 'No products yet',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFilterEmpty
                ? 'Try a different search or category'
                : 'Add your first product to start selling',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: AppColors.mutedText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedProductItem extends StatefulWidget {
  const _AnimatedProductItem({super.key, required this.child});

  final Widget child;

  @override
  State<_AnimatedProductItem> createState() => _AnimatedProductItemState();
}

class _AnimatedProductItemState extends State<_AnimatedProductItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

class _DismissibleProductCard extends StatelessWidget {
  const _DismissibleProductCard({
    required this.product,
    required this.onSwipeDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductModel product;
  final VoidCallback onSwipeDelete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onSwipeDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
            const SizedBox(height: 4),
            Text(
              'Delete',
              style: GoogleFonts.inter(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      child: _ProductCard(
        product: product,
        onEdit: onEdit,
        onDelete: onDelete,
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final lowStock = product.stock < 10;

    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 22,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ProductIcon(product: product, size: 44),
          ),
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
                    color: AppColors.darkText,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                const SizedBox(height: 8),
                Text(
                  CurrencyUtils.format(product.pricePkr),
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: lowStock
                      ? AppColors.danger.withValues(alpha: 0.1)
                      : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${product.stock} in stock',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: lowStock ? AppColors.danger : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _iconBtn(Icons.edit_outlined, AppColors.info, onEdit),
                  const SizedBox(width: 4),
                  _iconBtn(Icons.delete_outline_rounded, AppColors.danger, onDelete),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/utils/visual_assets.dart';
import '../../models/product_model.dart';
import '../../models/vendor_model.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/vendor_provider.dart';
import '../../widgets/design/icon_container.dart';
import '../../widgets/design/product_icon.dart';
import '../../widgets/design/vendor_icon.dart';
import 'product_detail_screen.dart';
import 'vendor_profile_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  String? _categoryFilter;

  static final _categories = [
    _Cat('Electronics', Icons.bolt_rounded, AppColors.info),
    _Cat('Fashion', Icons.checkroom_rounded, AppColors.purple),
    _Cat('Home', Icons.home_rounded, const Color(0xFF0EA5E9)),
    _Cat('Sports', Icons.sports_soccer_rounded, AppColors.primary),
    _Cat('Food', Icons.restaurant_rounded, const Color(0xFFEF4444)),
    _Cat('Beauty', Icons.spa_rounded, const Color(0xFFEC4899)),
    _Cat('Gadgets', Icons.watch_rounded, AppColors.darkText),
    _Cat('More', Icons.grid_view_rounded, AppColors.mutedText),
  ];

  static const _banners = [
    _Banner('Flash Sale', 'Up to 40% off today', [Color(0xFF16C784), Color(0xFF0EA66B)]),
    _Banner('Free Delivery', 'Orders above PKR 2,000', [Color(0xFF3B82F6), Color(0xFF6366F1)]),
    _Banner('New Vendors', 'Shop Karachi & Lahore', [Color(0xFFF59E0B), Color(0xFFEF4444)]),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ProductModel> _filter(List<ProductModel> all) {
    return all.where((p) {
      final q = _search.toLowerCase();
      final searchOk = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.vendorName.toLowerCase().contains(q);
      final catOk = _categoryFilter == null ||
          _categoryFilter == 'More' ||
          p.category == _categoryFilter ||
          (_categoryFilter == 'Food' && p.category == 'Grocery');
      return searchOk && catOk;
    }).toList();
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<CatalogProvider>().refresh(),
      context.read<VendorProvider>().refresh(),
    ]);
  }

  void _openProduct(ProductModel p) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ProductDetailScreen(productId: p.id),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: AppDecorations.anim,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<CatalogProvider>().products;
    final vendors = context.watch<VendorProvider>().featuredVendors;
    final filtered = _filter(products);
    final trending = products.take(8).toList();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Material(
                elevation: 0,
                shadowColor: Colors.black.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  decoration: AppDecorations.card(radius: 14),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _search = v),
                    style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                    decoration: AppDecorations.searchField(
                      hint: 'Search products, brands, vendors...',
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _AutoBannerCarousel(banners: _banners),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Categories',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.88,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final c = _categories[i];
                  final selected = _categoryFilter == c.name;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _categoryFilter = selected ? null : c.name;
                    }),
                    child: AnimatedContainer(
                      duration: AppDecorations.anim,
                      curve: AppDecorations.animCurve,
                      decoration: AppDecorations.card(
                        color: selected ? AppColors.primaryLight : Colors.white,
                        radius: 14,
                      ).copyWith(
                        border: Border.all(
                          color: selected ? AppColors.primary : AppDecorations.cardBorder,
                          width: selected ? 1.5 : 0.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconContainer(
                            icon: c.icon,
                            color: c.color,
                            size: 40,
                            iconSize: 20,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.name,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: _categories.length,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Featured Vendors',
                style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 152,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: vendors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => _VendorCard(
                  vendor: vendors[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => VendorProfileScreen(vendor: vendors[i]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Trending Products',
                style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final p = _search.isNotEmpty || _categoryFilter != null
                      ? filtered[i]
                      : trending[i];
                  return _ProductCard(
                    product: p,
                    inCart: context.watch<CartProvider>().isInCart(p.id),
                    onTap: () => _openProduct(p),
                    onAdd: () async {
                      if (p.stock <= 0) return;
                      final error =
                          await context.read<CartProvider>().addItem(p);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            error ?? 'Added ${p.name}',
                            style: GoogleFonts.inter(),
                          ),
                          duration: const Duration(seconds: 1),
                          backgroundColor:
                              error != null ? AppColors.danger : null,
                        ),
                      );
                    },
                  );
                },
                childCount: _search.isNotEmpty || _categoryFilter != null
                    ? filtered.length
                    : trending.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Cat {
  const _Cat(this.name, this.icon, this.color);
  final String name;
  final IconData icon;
  final Color color;
}

class _Banner {
  const _Banner(this.title, this.subtitle, this.colors);
  final String title;
  final String subtitle;
  final List<Color> colors;
}

class _AutoBannerCarousel extends StatefulWidget {
  const _AutoBannerCarousel({required this.banners});

  final List<_Banner> banners;

  @override
  State<_AutoBannerCarousel> createState() => _AutoBannerCarouselState();
}

class _AutoBannerCarouselState extends State<_AutoBannerCarousel> {
  late final PageController _pageController;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || widget.banners.isEmpty) return;
      final next = (_index + 1) % widget.banners.length;
      _pageController.animateToPage(
        next,
        duration: AppDecorations.anim,
        curve: AppDecorations.animCurve,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 128,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _index = i),
            itemCount: widget.banners.length,
            itemBuilder: (_, i) {
              final b = widget.banners[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: b.colors,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppDecorations.cardShadow,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Icon(
                        VisualAssets.bannerIcon(i),
                        size: 120,
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconContainer(
                            icon: VisualAssets.bannerIcon(i),
                            color: Colors.white,
                            size: 44,
                            iconSize: 22,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            b.title,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            b.subtitle,
                            style: GoogleFonts.inter(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.banners.length, (i) {
            final active = i == _index;
            return AnimatedContainer(
              duration: AppDecorations.anim,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({required this.vendor, required this.onTap});

  final VendorModel vendor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 168,
          padding: const EdgeInsets.all(16),
          decoration: AppDecorations.card(radius: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  VendorIcon(vendor: vendor, size: 44),
                  const Spacer(),
                  if (vendor.isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Active',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              Text(
                vendor.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              Text(
                vendor.category,
                style: GoogleFonts.inter(fontSize: 11, color: AppColors.mutedText),
              ),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: AppColors.warning, size: 14),
                  Text(
                    ' ${vendor.rating}',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.inCart,
    required this.onTap,
    required this.onAdd,
  });

  final ProductModel product;
  final bool inCart;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final out = product.stock <= 0;
    final color = VisualAssets.colorForCategory(product.category);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: out ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: AppDecorations.anim,
          curve: AppDecorations.animCurve,
          decoration: AppDecorations.card(
            color: out ? AppColors.background : Colors.white,
            radius: 16,
          ).copyWith(
            border: Border.all(
              color: inCart ? AppColors.primary : AppDecorations.cardBorder,
              width: inCart ? 1.5 : 0.5,
            ),
          ),
          child: Opacity(
            opacity: out ? 0.55 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              color.withValues(alpha: 0.2),
                              color.withValues(alpha: 0.04),
                            ],
                          ),
                        ),
                        child: Center(
                          child: Hero(
                            tag: 'product_hero_${product.id}',
                            child: ProductIcon(product: product, size: 56),
                          ),
                        ),
                      ),
                      if (product.onSale)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '-${product.discountPercent}%',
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
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                      const SizedBox(height: 4),
                      Text(
                        product.priceLabel,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: out ? null : onAdd,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Add to Cart'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

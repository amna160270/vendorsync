import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../inventory/inventory_screen.dart';
import '../orders/orders_screen.dart';
import '../pos/pos_screen.dart';
import '../products/products_screen.dart';
import 'vendor_dashboard_screen.dart';

class VendorMainScreen extends StatefulWidget {
  const VendorMainScreen({super.key});

  @override
  State<VendorMainScreen> createState() => _VendorMainScreenState();
}

class _VendorMainScreenState extends State<VendorMainScreen> {
  static const _navBg = Color(0xFF0F172A);
  static const _active = Color(0xFF16C784);
  static const _inactive = Colors.white60;

  final _pageController = PageController();
  int _currentIndex = 0;

  static const _tabs = [
    _NavTab(Icons.dashboard_rounded, 'Home'),
    _NavTab(Icons.inventory_2_rounded, 'Products'),
    _NavTab(Icons.receipt_long_rounded, 'Orders'),
    _NavTab(Icons.warehouse_rounded, 'Inventory'),
    _NavTab(Icons.point_of_sale_rounded, 'POS'),
  ];

  final _screens = const [
    VendorDashboardScreen(),
    ProductsScreen(),
    OrdersScreen(),
    InventoryScreen(),
    PosScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vendorId = context.read<AuthProvider>().user?.vendorId;
      if (vendorId != null) {
        context.read<OrderProvider>().loadVendorOrders(vendorId);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTap(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendorId = context.watch<AuthProvider>().user?.vendorId;
    final pendingCount = vendorId != null
        ? context.watch<OrderProvider>().pendingCountForVendor(vendorId)
        : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (i) => setState(() => _currentIndex = i),
        children: _screens,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: _navBg,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final tab = _tabs[index];
              final selected = _currentIndex == index;
              final showBadge = index == 2 && pendingCount > 0;

              return Expanded(
                child: GestureDetector(
                  onTap: () => _onTabTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            tab.icon,
                            size: 24,
                            color: selected ? _active : _inactive,
                          ),
                          if (showBadge)
                            Positioned(
                              right: -10,
                              top: -6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                constraints: const BoxConstraints(minWidth: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _navBg,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  pendingCount > 9 ? '9+' : '$pendingCount',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tab.label,
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? _active : _inactive,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        width: selected ? 5 : 0,
                        height: selected ? 5 : 0,
                        decoration: BoxDecoration(
                          color: _active,
                          shape: BoxShape.circle,
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: _active.withValues(alpha: 0.6),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  const _NavTab(this.icon, this.label);
  final IconData icon;
  final String label;
}

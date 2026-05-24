import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/customer/edit_profile_bottom_sheet.dart';
import '../auth/login_screen.dart';

class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({
    super.key,
    this.onOrdersTap,
  });

  final VoidCallback? onOrdersTap;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final orderCount = context
        .watch<OrderProvider>()
        .ordersForCustomer(user?.id ?? '')
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primary,
                child: Text(
                  (user?.name.isNotEmpty == true) ? user!.name[0] : 'C',
                  style: GoogleFonts.inter(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: () => EditProfileBottomSheet.show(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            user?.name ?? 'Customer',
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Center(
          child: Text(
            user?.email ?? '',
            style: GoogleFonts.inter(color: AppColors.mutedText),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            _StatBox(label: 'Orders', value: '$orderCount'),
            const SizedBox(width: 10),
            const _StatBox(label: 'Wishlist', value: '12'),
            const SizedBox(width: 10),
            const _StatBox(label: 'Reviews', value: '8'),
          ],
        ),
        const SizedBox(height: 24),
        _MenuItem(
          icon: Icons.receipt_long_rounded,
          title: 'My Orders',
          onTap: onOrdersTap,
        ),
        _MenuItem(
          icon: Icons.location_on_outlined,
          title: 'Addresses',
          subtitle: user?.city ?? 'Karachi',
          onTap: () => _showSnack(context, 'Address book coming soon'),
        ),
        _MenuItem(
          icon: Icons.payment_rounded,
          title: 'Payment Methods',
          subtitle: 'COD, EasyPaisa, JazzCash',
          onTap: () => _showSnack(context, 'Manage payment methods'),
        ),
        _MenuItem(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications',
          onTap: () => _showSnack(context, 'Notification settings'),
        ),
        _MenuItem(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          onTap: () => _showSnack(context, 'Support: help@vendorsync.pk'),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () async {
              final nav = Navigator.of(context);
              await context.read<AuthProvider>().logout();
              nav.pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            label: Text(
              'Sign Out',
              style: GoogleFonts.inter(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.danger),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.inter()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.mutedText,
                ),
              )
            : null,
        trailing: const Icon(Icons.chevron_right_rounded,
            color: AppColors.mutedText),
      ),
    );
  }
}

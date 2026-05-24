import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/enums/vendor_status.dart';
import '../../models/vendor_model.dart';
import '../../providers/vendor_provider.dart';
import '../../widgets/design/vendor_icon.dart';
import '../../widgets/admin/vendor_detail_bottom_sheet.dart';

class VendorManagementScreen extends StatefulWidget {
  const VendorManagementScreen({super.key});

  @override
  State<VendorManagementScreen> createState() => _VendorManagementScreenState();
}

class _VendorManagementScreenState extends State<VendorManagementScreen> {
  VendorStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VendorProvider>();
    final list = provider.vendorsByStatus(_filter);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vendors',
                    style: GoogleFonts.inter(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${provider.vendors.length} registered on platform',
                    style: GoogleFonts.inter(
                      color: AppColors.mutedText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  _FilterChip(
                    label: 'Active',
                    selected: _filter == VendorStatus.active,
                    onTap: () =>
                        setState(() => _filter = VendorStatus.active),
                  ),
                  _FilterChip(
                    label: 'Pending',
                    selected: _filter == VendorStatus.pending,
                    onTap: () =>
                        setState(() => _filter = VendorStatus.pending),
                  ),
                  _FilterChip(
                    label: 'Suspended',
                    selected: _filter == VendorStatus.suspended,
                    onTap: () =>
                        setState(() => _filter = VendorStatus.suspended),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(
                        'No vendors in this category',
                        style: GoogleFonts.inter(color: AppColors.mutedText),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: list.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _VendorCard(
                          vendor: list[i],
                          onViewDetails: () => VendorDetailBottomSheet.show(
                            context,
                            list[i].id,
                          ),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0F172A) : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? const Color(0xFF0F172A) : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: selected ? AppColors.primary : AppColors.mutedText,
            ),
          ),
        ),
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({
    required this.vendor,
    required this.onViewDetails,
  });

  final VendorModel vendor;
  final VoidCallback onViewDetails;

  Color _statusColor(VendorStatus s) {
    switch (s) {
      case VendorStatus.active:
        return AppColors.primary;
      case VendorStatus.pending:
        return AppColors.warning;
      case VendorStatus.suspended:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<VendorProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFF0F172A),
                child: VendorIcon(vendor: vendor, size: 48),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${vendor.category} · ${vendor.city}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: AppColors.warning, size: 16),
                        Text(
                          ' ${vendor.rating}',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${CurrencyUtils.formatCompact(vendor.revenuePkr)} · ${vendor.orderCount} orders',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(vendor.status).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  vendor.status.label,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _statusColor(vendor.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (vendor.status == VendorStatus.pending)
                Expanded(
                  child: _ActionBtn(
                    label: 'Approve',
                    color: AppColors.primary,
                    onTap: () => provider.approveVendor(vendor.id),
                  ),
                ),
              if (vendor.status == VendorStatus.pending) const SizedBox(width: 8),
              if (vendor.status != VendorStatus.suspended)
                Expanded(
                  child: _ActionBtn(
                    label: 'Suspend',
                    color: AppColors.danger,
                    outlined: true,
                    onTap: () => provider.suspendVendor(vendor.id),
                  ),
                ),
              if (vendor.status == VendorStatus.suspended) ...[
                Expanded(
                  child: _ActionBtn(
                    label: 'Approve',
                    color: AppColors.primary,
                    onTap: () => provider.approveVendor(vendor.id),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBtn(
                  label: 'View Details',
                  color: const Color(0xFF0F172A),
                  outlined: true,
                  onTap: onViewDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({
    required this.label,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: outlined ? Colors.transparent : color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: outlined
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                )
              : null,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: outlined ? color : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

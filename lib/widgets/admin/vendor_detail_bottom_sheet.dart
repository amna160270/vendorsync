import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/enums/vendor_status.dart';
import '../../models/vendor_model.dart';
import '../../providers/vendor_provider.dart';

class VendorDetailBottomSheet extends StatefulWidget {
  const VendorDetailBottomSheet({super.key, required this.vendorId});

  final String vendorId;

  static Future<void> show(BuildContext context, String vendorId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VendorDetailBottomSheet(vendorId: vendorId),
    );
  }

  @override
  State<VendorDetailBottomSheet> createState() =>
      _VendorDetailBottomSheetState();
}

class _VendorDetailBottomSheetState extends State<VendorDetailBottomSheet> {
  late TextEditingController _commissionCtrl;

  @override
  void initState() {
    super.initState();
    final vendor = context.read<VendorProvider>().vendorById(widget.vendorId);
    _commissionCtrl = TextEditingController(
      text: (vendor?.commissionRate ?? 12).toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _commissionCtrl.dispose();
    super.dispose();
  }

  void _saveCommission(VendorModel vendor) {
    final rate = double.tryParse(_commissionCtrl.text.trim());
    if (rate == null) return;
    context.read<VendorProvider>().updateCommission(vendor.id, rate);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Commission updated', style: GoogleFonts.inter()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _confirmDelete(VendorModel vendor) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete vendor?',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text(
          'Remove ${vendor.name} permanently? This cannot be undone.',
          style: GoogleFonts.inter(color: AppColors.mutedText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<VendorProvider>().deleteVendor(vendor.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Delete',
                style: GoogleFonts.inter(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendor = context.watch<VendorProvider>().vendorById(widget.vendorId);
    if (vendor == null) {
      return const SizedBox.shrink();
    }

    final history = _revenueHistory(vendor);

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: const Color(0xFF0F172A),
                    child: Text(vendor.logoEmoji,
                        style: const TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vendor.name,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          vendor.status.label,
                          style: GoogleFonts.inter(
                            color: _statusColor(vendor.status),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _InfoRow(label: 'Owner', value: vendor.ownerName),
              _InfoRow(label: 'City', value: vendor.city),
              _InfoRow(label: 'Category', value: vendor.category),
              _InfoRow(
                label: 'Joined',
                value:
                    '${vendor.joinedAt.day}/${vendor.joinedAt.month}/${vendor.joinedAt.year}',
              ),
              _InfoRow(
                label: 'Wallet balance',
                value: CurrencyUtils.format(vendor.walletBalancePkr),
              ),
              const SizedBox(height: 16),
              Text(
                'Commission rate (%)',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commissionCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '12',
                        suffixText: '%',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () => _saveCommission(vendor),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                    child: Text('Save', style: GoogleFonts.inter()),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Revenue history',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              ...history.map(
                (h) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(h.$1, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                        Text(
                          CurrencyUtils.format(h.$2),
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (vendor.status == VendorStatus.pending)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      context.read<VendorProvider>().approveVendor(vendor.id);
                      Navigator.pop(context);
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Approve Vendor',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                  ),
                ),
              if (vendor.status != VendorStatus.suspended) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      context.read<VendorProvider>().suspendVendor(vendor.id);
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Suspend Vendor',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _confirmDelete(vendor),
                  child: Text(
                    'Delete Vendor',
                    style: GoogleFonts.inter(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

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

  List<(String, double)> _revenueHistory(VendorModel vendor) {
    final base = vendor.revenuePkr;
    if (base <= 0) {
      return const [('No revenue yet', 0)];
    }
    return [
      ('This month', base * 0.28),
      ('Last month', base * 0.24),
      ('2 months ago', base * 0.22),
      ('3 months ago', base * 0.26),
    ];
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(color: AppColors.mutedText)),
          Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

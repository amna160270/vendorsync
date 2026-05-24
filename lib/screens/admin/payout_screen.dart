import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/enums/vendor_status.dart';
import '../../models/payout_record_model.dart';
import '../../models/vendor_model.dart';
import '../../providers/vendor_provider.dart';
import '../../widgets/design/vendor_icon.dart';

class PayoutScreen extends StatelessWidget {
  const PayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VendorProvider>();
    final pendingVendors = provider.vendors
        .where(
          (v) =>
              v.walletBalancePkr > 0 && v.status == VendorStatus.active,
        )
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            Text(
              'Payouts',
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${CurrencyUtils.format(provider.pendingPayoutsTotal)} pending across vendors',
              style: GoogleFonts.inter(
                color: AppColors.mutedText,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Total Pending',
                    value: CurrencyUtils.formatCompact(
                      provider.pendingPayoutsTotal,
                    ),
                    icon: Icons.hourglass_top_rounded,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryCard(
                    label: 'Processed (Month)',
                    value: CurrencyUtils.formatCompact(
                      provider.processedThisMonth,
                    ),
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _SummaryCard(
              label: 'Commission Held',
              value: CurrencyUtils.formatCompact(provider.commissionHeld),
              icon: Icons.lock_outline_rounded,
              color: AppColors.purple,
              fullWidth: true,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: pendingVendors.isEmpty
                    ? null
                    : () {
                        final count = provider.processAllPayouts();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              count > 0
                                  ? 'Processed $count payout(s)'
                                  : 'No payouts to process',
                              style: GoogleFonts.inter(),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                icon: const Icon(Icons.bolt_rounded),
                label: Text(
                  'Bulk Process All',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  disabledBackgroundColor: AppColors.border,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Vendor Payouts',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...provider.vendors.map(
              (v) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _VendorPayoutCard(vendor: v),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Payout History',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...provider.payoutHistory.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _HistoryRow(record: p),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Commission by Category',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...provider.commissionByCategory.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        e.key,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${e.value.toStringAsFixed(0)}%',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.fullWidth = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white60,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorPayoutCard extends StatelessWidget {
  const _VendorPayoutCard({required this.vendor});

  final VendorModel vendor;

  String _formatDate(DateTime? d) {
    if (d == null) return 'Never';
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<VendorProvider>();
    final isPending =
        vendor.walletBalancePkr > 0 && vendor.status == VendorStatus.active;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VendorIcon(vendor: vendor, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vendor.name,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Wallet: ${CurrencyUtils.format(vendor.walletBalancePkr)}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (isPending ? AppColors.warning : AppColors.primary)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isPending ? 'Pending' : 'Processed',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isPending ? AppColors.warning : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Last payout: ${_formatDate(vendor.lastPayoutDate)}',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.mutedText,
            ),
          ),
          if (isPending) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final ok = provider.processPayout(vendor.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Payout processed for ${vendor.name}'
                            : 'Could not process payout',
                        style: GoogleFonts.inter(),
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Process Payout',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.record});

  final PayoutRecordModel record;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.vendorName,
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${record.processedAt.day}/${record.processedAt.month}/${record.processedAt.year}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          Text(
            CurrencyUtils.format(record.amountPkr),
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

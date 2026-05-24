import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_utils.dart';
import '../../widgets/design/icon_container.dart';
import '../../data/seed/pakistani_seed_data.dart';
import '../../models/enums/order_status.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppColors.warning;
      case OrderStatus.processing:
        return AppColors.info;
      case OrderStatus.shipped:
        return AppColors.purple;
      case OrderStatus.delivered:
        return AppColors.primary;
      case OrderStatus.cancelled:
        return AppColors.danger;
    }
  }

  /// 0 = upcoming, 1 = current, 2 = done
  int _stepState(int stepIndex, OrderStatus status) {
    if (status == OrderStatus.cancelled) {
      return stepIndex == 0 ? 2 : 0;
    }
    switch (status) {
      case OrderStatus.pending:
        if (stepIndex == 0) return 2;
        return 0;
      case OrderStatus.processing:
        if (stepIndex <= 1) return 2;
        return 0;
      case OrderStatus.shipped:
        if (stepIndex <= 1) return 2;
        if (stepIndex == 2) return 1;
        return 0;
      case OrderStatus.delivered:
        return 2;
      case OrderStatus.cancelled:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderProvider>().orderById(widget.orderId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.darkText),
        title: Text(
          order?.displayId ?? 'Track Order',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w800,
            color: AppColors.darkText,
          ),
        ),
        actions: [
          if (order != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(order.status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status.label,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: _statusColor(order.status),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: order == null
          ? Center(
              child: Text(
                'Order not found',
                style: GoogleFonts.inter(color: AppColors.mutedText),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                if (order.status == OrderStatus.cancelled)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cancel_rounded,
                            color: AppColors.danger),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This order was cancelled',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                _TimelineCard(
                  order: order,
                  stepState: _stepState,
                  pulseAnimation: _pulseController,
                ),
                const SizedBox(height: 16),
                _CourierCard(order: order),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Estimated delivery: ${DateFormat('dd MMM yyyy').format(order.createdAt.add(const Duration(days: 4)))}',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Order items',
                  style: GoogleFonts.inter(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ..._items(order).map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        IconContainer(
                          icon: Icons.shopping_bag_outlined,
                          color: AppColors.primary,
                          size: 40,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Qty ${item.quantity}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          CurrencyUtils.format(item.lineTotal),
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Connecting you with ${order.vendorName}…',
                            style: GoogleFonts.inter(),
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: Text(
                      'Contact Vendor',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<_ItemRow> _items(OrderModel order) {
    if (order.items.isNotEmpty) {
      return order.items
          .map(
            (i) => _ItemRow(
              name: i.name,
              quantity: i.quantity,
              lineTotal: i.lineTotal,
            ),
          )
          .toList();
    }
    return order.previewProductNames
        .map(
          (n) => _ItemRow(name: n, quantity: 1, lineTotal: 0),
        )
        .toList();
  }
}

class _ItemRow {
  const _ItemRow({
    required this.name,
    required this.quantity,
    required this.lineTotal,
  });

  final String name;
  final int quantity;
  final double lineTotal;
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.order,
    required this.stepState,
    required this.pulseAnimation,
  });

  final OrderModel order;
  final int Function(int stepIndex, OrderStatus status) stepState;
  final Animation<double> pulseAnimation;

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Order Placed',
      'Confirmed',
      'Shipped',
      'Out for Delivery',
      'Delivered',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery timeline',
            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((entry) {
            final i = entry.key;
            final title = entry.value;
            final state = stepState(i, order.status);
            final isShippedPulse = title == 'Shipped' &&
                state == 1 &&
                order.status == OrderStatus.shipped;

            return _TimelineStep(
              title: title,
              state: state,
              isLast: i == steps.length - 1,
              pulseAnimation: isShippedPulse ? pulseAnimation : null,
            );
          }),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.state,
    required this.isLast,
    this.pulseAnimation,
  });

  final String title;
  final int state;
  final bool isLast;
  final Animation<double>? pulseAnimation;

  @override
  Widget build(BuildContext context) {
    final done = state == 2;
    final isCurrent = state == 1;
    final dotColor = done
        ? AppColors.primary
        : isCurrent
            ? AppColors.warning
            : AppColors.border;

    Widget dot = Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: done ? AppColors.primary : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: dotColor,
          width: isCurrent ? 3 : 2,
        ),
      ),
      child: done
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : isCurrent
              ? Icon(Icons.circle, size: 10, color: dotColor)
              : null,
    );

    if (pulseAnimation != null) {
      dot = AnimatedBuilder(
        animation: pulseAnimation!,
        builder: (_, child) {
          return Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.warning
                      .withValues(alpha: 0.3 + pulseAnimation!.value * 0.4),
                  blurRadius: 8 + pulseAnimation!.value * 6,
                  spreadRadius: pulseAnimation!.value * 2,
                ),
              ],
            ),
            child: child,
          );
        },
        child: dot,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            dot,
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: done ? AppColors.primary : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontWeight:
                    done || isCurrent ? FontWeight.w700 : FontWeight.w500,
                color: done
                    ? AppColors.darkText
                    : isCurrent
                        ? AppColors.warning
                        : AppColors.mutedText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final courier = order.courier ?? PakistaniSeedData.couriers.first;
    final tracking = order.trackingId ?? 'Pending assignment';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping_rounded,
                  color: AppColors.primary),
              const SizedBox(width: 10),
              Text(
                'Courier',
                style: GoogleFonts.inter(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            courier,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tracking ID: $tracking',
            style: GoogleFonts.inter(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

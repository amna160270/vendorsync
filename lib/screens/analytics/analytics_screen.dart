import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/visual_assets.dart';
import '../../widgets/design/icon_container.dart';
import '../../core/utils/currency_utils.dart';
import '../../models/analytics_point.dart';
import '../../models/enums/analytics_date_range.dart';
import '../../models/enums/user_role.dart';
import '../../models/top_product_stat.dart';
import '../../models/vendor_performance.dart';
import '../../providers/analytics_provider.dart';
import '../../providers/auth_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _pieColors = [
    AppColors.primary,
    AppColors.info,
    AppColors.purple,
    AppColors.warning,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatAxisY(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(0)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
    return value.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final analytics = context.watch<AnalyticsProvider>();
    final isVendor =
        context.watch<AuthProvider>().role == UserRole.vendor;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              range: analytics.range,
              onRangeChanged: (r) => analytics.load(range: r),
              onExport: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Export scheduled — CSV will be ready shortly',
                      style: GoogleFonts.inter(),
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.mutedText,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
                tabs: const [
                  Tab(text: 'Revenue'),
                  Tab(text: 'Orders'),
                  Tab(text: 'Products'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: analytics.isLoading
                  ? const _AnalyticsShimmer()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _RevenueTab(
                          analytics: analytics,
                          formatAxisY: _formatAxisY,
                          showVendorPerf: isVendor,
                        ),
                        _OrdersTab(
                          analytics: analytics,
                          formatAxisY: _formatAxisY,
                        ),
                        _ProductsTab(
                          analytics: analytics,
                          pieColors: _pieColors,
                          showVendorPerf: isVendor,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.range,
    required this.onRangeChanged,
    required this.onExport,
  });

  final AnalyticsDateRange range;
  final ValueChanged<AnalyticsDateRange> onRangeChanged;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Text(
              'Analytics',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<AnalyticsDateRange>(
                value: range,
                items: AnalyticsDateRange.values
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r.label, style: GoogleFonts.inter(fontSize: 13)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onRangeChanged(v);
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onExport,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.darkText,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.download_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _RevenueTab extends StatelessWidget {
  const _RevenueTab({
    required this.analytics,
    required this.formatAxisY,
    required this.showVendorPerf,
  });

  final AnalyticsProvider analytics;
  final String Function(double) formatAxisY;
  final bool showVendorPerf;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        _HeroRevenueCard(
          total: analytics.totalRevenue,
          growth: analytics.growthPercent,
        ),
        const SizedBox(height: 16),
        _DarkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Revenue Trend',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: _RevenueLineChart(
                  data: analytics.revenueTrend,
                  formatAxisY: formatAxisY,
                ),
              ),
            ],
          ),
        ),
        if (showVendorPerf) ...[
          const SizedBox(height: 16),
          _VendorPerformanceCard(perf: analytics.vendorPerformance),
        ],
      ],
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.analytics,
    required this.formatAxisY,
  });

  final AnalyticsProvider analytics;
  final String Function(double) formatAxisY;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: _MiniStatCard(
                label: 'Total Orders',
                value: '${analytics.totalOrders}',
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniStatCard(
                label: 'Completed',
                value: '${analytics.completedOrders}',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MiniStatCard(
                label: 'Cancelled',
                value: '${analytics.cancelledOrders}',
                color: AppColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Orders',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: _OrdersBarChart(data: analytics.dailyOrders),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductsTab extends StatelessWidget {
  const _ProductsTab({
    required this.analytics,
    required this.pieColors,
    required this.showVendorPerf,
  });

  final AnalyticsProvider analytics;
  final List<Color> pieColors;
  final bool showVendorPerf;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        _WhiteCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Top Selling Products',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              ...analytics.topProducts.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _TopProductRow(product: p),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _DarkCard(
          child: Column(
            children: [
              Text(
                'Sales by Category',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: _CategoryPieChart(
                  data: analytics.categoryShare,
                  colors: pieColors,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: List.generate(analytics.categoryShare.length, (i) {
                  final c = analytics.categoryShare[i];
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: pieColors[i % pieColors.length],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${c.label} ${c.value.toInt()}%',
                        style: GoogleFonts.inter(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
        if (showVendorPerf) ...[
          const SizedBox(height: 16),
          _VendorPerformanceCard(perf: analytics.vendorPerformance),
        ],
      ],
    );
  }
}

class _HeroRevenueCard extends StatelessWidget {
  const _HeroRevenueCard({required this.total, required this.growth});

  final double total;
  final double growth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16C784), Color(0xFF0EA66B)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Revenue',
            style: GoogleFonts.inter(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            CurrencyUtils.format(total),
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(
                '+${growth.toStringAsFixed(1)}% vs last period',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RevenueLineChart extends StatelessWidget {
  const _RevenueLineChart({
    required this.data,
    required this.formatAxisY,
  });

  final List<AnalyticsPoint> data;
  final String Function(double) formatAxisY;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final spots = List.generate(
      data.length,
      (i) => FlSpot(i.toDouble(), data[i].value),
    );
    final maxY = data.fold<double>(0, (m, p) => p.value > m ? p.value : m) * 1.15;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.white.withValues(alpha: 0.08),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (v, _) => Text(
                formatAxisY(v),
                style: GoogleFonts.inter(fontSize: 10, color: Colors.white54),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= data.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    data[i].label,
                    style: GoogleFonts.inter(fontSize: 10, color: Colors.white54),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            color: AppColors.primary,
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: AppColors.primary,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary.withValues(alpha: 0.4),
                  AppColors.primary.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 450),
    );
  }
}

class _OrdersBarChart extends StatelessWidget {
  const _OrdersBarChart({required this.data});

  final List<AnalyticsPoint> data;

  @override
  Widget build(BuildContext context) {
    final maxY = data.fold<double>(0, (m, p) => p.value > m ? p.value : m) * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: AppColors.border, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (v, _) => Text(
                v.toInt().toString(),
                style: GoogleFonts.inter(fontSize: 10, color: AppColors.mutedText),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= data.length) return const SizedBox.shrink();
                return Text(
                  data[i].label,
                  style: GoogleFonts.inter(fontSize: 10, color: AppColors.mutedText),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(data.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: data[i].value,
                width: 20,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                color: AppColors.primary,
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _CategoryPieChart extends StatelessWidget {
  const _CategoryPieChart({required this.data, required this.colors});

  final List<AnalyticsPoint> data;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 48,
        sections: List.generate(data.length, (i) {
          return PieChartSectionData(
            value: data[i].value,
            title: '${data[i].value.toInt()}%',
            color: colors[i % colors.length],
            radius: 52,
            titleStyle: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          );
        }),
      ),
    );
  }
}

class _TopProductRow extends StatelessWidget {
  const _TopProductRow({required this.product});

  final TopProductStat product;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '#${product.rank}',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w800,
            color: AppColors.mutedText,
          ),
        ),
        const SizedBox(width: 10),
        IconContainer(
          icon: VisualAssets.iconForCategory(product.name),
          color: VisualAssets.colorForCategory(product.name),
          size: 40,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
              Text(
                '${product.unitsSold} units · ${CurrencyUtils.formatCompact(product.revenuePkr)}',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: product.sharePercent / 100,
                  minHeight: 6,
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${product.sharePercent.toInt()}%',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _VendorPerformanceCard extends StatelessWidget {
  const _VendorPerformanceCard({required this.perf});

  final VendorPerformance perf;

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vendor Performance',
            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ...List.generate(5, (i) {
                final filled = i < perf.rating.floor();
                final half = i == perf.rating.floor() &&
                    perf.rating - perf.rating.floor() >= 0.5;
                return Icon(
                  filled
                      ? Icons.star_rounded
                      : half
                          ? Icons.star_half_rounded
                          : Icons.star_outline_rounded,
                  color: AppColors.warning,
                  size: 28,
                );
              }),
              const SizedBox(width: 8),
              Text(
                perf.rating.toStringAsFixed(1),
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _perfRow('Response rate', perf.responseRate),
          _perfRow('On-time delivery', perf.onTimeDelivery),
          _perfRow('Customer return rate', perf.returnRate, isReturn: true),
        ],
      ),
    );
  }

  Widget _perfRow(String label, double value, {bool isReturn = false}) {
    final color = isReturn ? AppColors.danger : AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: GoogleFonts.inter(fontSize: 13)),
          ),
          Text(
            '${value.toStringAsFixed(1)}%',
            style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.darkText,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: Colors.white60,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkCard extends StatelessWidget {
  const _DarkCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkText,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _AnalyticsShimmer extends StatefulWidget {
  const _AnalyticsShimmer();

  @override
  State<_AnalyticsShimmer> createState() => _AnalyticsShimmerState();
}

class _AnalyticsShimmerState extends State<_AnalyticsShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final opacity = 0.3 + _controller.value * 0.4;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _shimmerBox(height: 120, opacity: opacity),
            const SizedBox(height: 16),
            _shimmerBox(height: 240, opacity: opacity),
            const SizedBox(height: 16),
            _shimmerBox(height: 100, opacity: opacity),
          ],
        );
      },
    );
  }

  Widget _shimmerBox({required double height, required double opacity}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

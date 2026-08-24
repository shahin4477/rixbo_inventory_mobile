import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/services/network_provider.dart';
import '../../core/theme/theme_color.dart';
import '../../l10n/app_localizations.dart';
import '../../core/constants/app_text.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_loader.dart';
import '../../shared/widgets/custom_text.dart';
import '../product/product_detail_page.dart';
import '../product/product_page.dart';
import '../product/product_provider.dart';
import '../sales_history/sales_history_page.dart';
import 'dashboard_model.dart';
import 'dashboard_provider.dart';

const _monthLetters = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<DashboardProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadDashboard(isRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final network = Provider.of<NetworkProvider>(context);

    return Scaffold(
      backgroundColor: tc.bg,
      body: Column(
        children: [
          _StickyHeader(tc: tc, t: t, isOnline: network.isOnline),
          Expanded(
            child: Consumer<DashboardProvider>(
              builder: (context, prov, _) {
                final data = prov.data;

                if (data == null && prov.isLoading) {
                  return const CustomLoader();
                }

                if (data == null) {
                  return _EmptyState(
                    tc: tc,
                    message: t.failedToLoadDashboard,
                    onRetry: () => prov.loadDashboard(isRefresh: true),
                  );
                }

                return RefreshIndicator(
                  color: tc.accent,
                  onRefresh: () => prov.loadDashboard(isRefresh: true),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      20,
                      AppSpacing.gutter,
                      20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (prov.isOffline)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CustomText(
                              t.showingCachedData,
                              fontSize: 12,
                              color: tc.amberInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        _TodaySummaryCard(tc: tc, t: t, summary: data.summary),
                        _StatGrid(tc: tc, t: t, statistics: data.statistics),
                        const SizedBox(height: 14),
                        _MonthlyChartCard(
                          tc: tc,
                          t: t,
                          chart: data.monthlyChart,
                        ),
                        const SizedBox(height: 14),
                        _BusinessSnapshot(tc: tc, t: t, summary: data.summary),
                        const SizedBox(height: 22),
                        _SectionHeader(
                          tc: tc,
                          title: t.topSellingProducts,
                          onViewAll: () {
                            context
                                .read<ProductProvider>()
                                .setFilter(ProductFilter.all);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProductPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        if (data.topSellingProducts.isEmpty)
                          _InlineEmpty(tc: tc, text: t.noDataFound)
                        else
                          Column(
                            children: [
                              for (final p in data.topSellingProducts)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 9),
                                  child: _TopSellingRow(
                                    tc: tc,
                                    t: t,
                                    product: p,
                                    rank: data.topSellingProducts.indexOf(p) +
                                        1,
                                    onTap: () => _openProduct(context, p.id),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 12),
                        _SectionHeader(
                          tc: tc,
                          title: t.lowStockAlerts,
                          onViewAll: () {
                            context
                                .read<ProductProvider>()
                                .setFilter(ProductFilter.lowStock);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProductPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        if (data.lowStockProducts.isEmpty)
                          _InlineEmpty(tc: tc, text: t.noDataFound)
                        else
                          Column(
                            children: [
                              for (final p in data.lowStockProducts)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 9),
                                  child: _LowStockRow(
                                    tc: tc,
                                    product: p,
                                    onTap: () => _openProduct(context, p.id),
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openProduct(BuildContext context, int id) {
    final cached = context.read<DashboardProvider>().findCachedProduct(id);
    if (cached != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailPage(product: cached)),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProductPage()),
      );
    }
  }
}

class _StickyHeader extends StatelessWidget {
  final ThemeColor tc;
  final AppLocalizations t;
  final bool isOnline;

  const _StickyHeader({required this.tc, required this.t, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthYear = DateFormat.yMMMM().format(now);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            MediaQuery.of(context).padding.top + 14,
            AppSpacing.gutter,
            14,
          ),
          decoration: BoxDecoration(
            color: tc.blurHeaderBg,
            border: Border(bottom: BorderSide(color: tc.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      monthYear,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tc.ink3,
                    ),
                    const SizedBox(height: 1),
                    Text(
                        t.dashboard,
                        style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
                    ),                    
                  ],
                ),
              ),
              Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tc.surface,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    border: Border.all(color: tc.chipLine),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    size: 17,
                    color: tc.ink2,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  final ThemeColor tc;
  final AppLocalizations t;
  final DashboardSummary summary;

  const _TodaySummaryCard({required this.tc, required this.t, required this.summary});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: tc.avatarBg,
        borderRadius: BorderRadius.circular(AppRadius.card),        
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  t.todaysSales.toUpperCase(),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 2),
                Text(
                  money.format(summary.todaySales),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: Colors.white,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 34,
            color: Colors.white.withValues(alpha: 0.14),
          ),
          const SizedBox(width: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomText(
                t.ordersToday.toUpperCase(),
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.6),
              ),
              const SizedBox(height: 2),
              Text(
                '${summary.todayOrders}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: Colors.white,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  final ThemeColor tc;
  final AppLocalizations t;
  final DashboardStatistics statistics;

  const _StatGrid({required this.tc, required this.t, required this.statistics});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.85,
      children: [
        _StatTile(
          tc: tc,
          label: t.totalSales,
          value: NumberFormat.currency(symbol: '\$', decimalDigits: 2)
              .format(statistics.totalSales.current),
          stat: statistics.totalSales,
          suffix: t.vsLastMonth,
          onTap: () => _goToSalesHistory(context),
        ),
        _StatTile(
          tc: tc,
          label: t.weeklySales,
          value: NumberFormat.currency(symbol: '\$', decimalDigits: 2)
              .format(statistics.weeklySales.current),
          stat: statistics.weeklySales,
          suffix: t.vsLastWeek,
          onTap: () => _goToSalesHistory(context),
        ),
        _StatTile(
          tc: tc,
          label: t.totalOrders,
          value: '${statistics.totalOrders.current}',
          stat: statistics.totalOrders,
          suffix: t.vsLastMonth,
          onTap: () => _goToSalesHistory(context),
        ),
        _StatTile(
          tc: tc,
          label: t.itemsSold,
          value: '${statistics.itemsSold.current}',
          stat: statistics.itemsSold,
          suffix: t.vsLastMonth,
          onTap: null,
        ),
      ],
    );
  }

  void _goToSalesHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SalesHistoryPage()),
    );
  }
}

class _StatTile extends StatelessWidget {
  final ThemeColor tc;
  final String label;
  final String value;
  final GrowthStat stat;
  final String suffix;
  final VoidCallback? onTap;

  const _StatTile({
    required this.tc,
    required this.label,
    required this.value,
    required this.stat,
    required this.suffix,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.line),
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(label, fontSize: 11.5, fontWeight: FontWeight.w600, color: tc.ink3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: tc.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            _GrowthBadge(tc: tc, stat: stat, suffix: suffix),
          ],
        ),
      ),
    );
  }
}

class _GrowthBadge extends StatelessWidget {
  final ThemeColor tc;
  final GrowthStat stat;
  final String suffix;

  const _GrowthBadge({required this.tc, required this.stat, required this.suffix});

  @override
  Widget build(BuildContext context) {
    final positive = stat.isPositive;
    final color = positive ? tc.emInk : tc.redInk;
    final bg = positive
        ? tc.emInk.withValues(alpha: 0.12)
        : tc.redInk.withValues(alpha: 0.10);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(
            positive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 10,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '${positive ? '+' : ''}${stat.growthRate.toStringAsFixed(0)}%',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: CustomText(
            suffix,
            fontSize: 11,
            color: tc.ink3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _MonthlyChartCard extends StatelessWidget {
  final ThemeColor tc;
  final AppLocalizations t;
  final MonthlyChart chart;

  const _MonthlyChartCard({required this.tc, required this.t, required this.chart});

  @override
  Widget build(BuildContext context) {
    final currentMonthIndex = DateTime.now().month - 1;
    final maxValue = chart.maxValue <= 0 ? 1 : chart.maxValue;
    final money = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                t.monthlySales,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: tc.ink,
              ),
              CustomText(
                '${chart.year}',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tc.ink3,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 88,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < 12; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i == 11 ? 0 : 6),
                      child: _ChartBar(
                        tc: tc,
                        value: i < chart.data.length ? chart.data[i] : 0,
                        maxValue: maxValue,
                        isCurrent: i == currentMonthIndex,
                        valueLabel: money.format(
                          i < chart.data.length ? chart.data[i] : 0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (int i = 0; i < 12; i++)
                Expanded(
                  child: CustomText(
                    _monthLetters[i],
                    align: TextAlign.center,
                    fontSize: 9.5,
                    fontWeight:
                        i == currentMonthIndex ? FontWeight.w700 : FontWeight.w400,
                    color: i == currentMonthIndex ? tc.accent : tc.ink3,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final ThemeColor tc;
  final num value;
  final num maxValue;
  final bool isCurrent;
  final String valueLabel;

  const _ChartBar({
    required this.tc,
    required this.value,
    required this.maxValue,
    required this.isCurrent,
    required this.valueLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = (value / maxValue).clamp(0.03, 1.0);

    return Tooltip(
      message: valueLabel,
      child: FractionallySizedBox(
        heightFactor: ratio.toDouble(),
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            color: isCurrent ? tc.accent : tc.iconSq,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

class _BusinessSnapshot extends StatelessWidget {
  final ThemeColor tc;
  final AppLocalizations t;
  final DashboardSummary summary;

  const _BusinessSnapshot({required this.tc, required this.t, required this.summary});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [     
          _SnapshotChip(
            tc: tc,
            value: '${summary.totalProducts}',
            label: t.products,
            onTap: () {
              context.read<ProductProvider>().setFilter(ProductFilter.all);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductPage()),
              );
            },
          ),
          const SizedBox(width: 10),
          _SnapshotChip(
            tc: tc,
            value: '${summary.lowStockCount}',
            label: t.lowStock,
            color: tc.amberInk,
            onTap: () {
              context
                  .read<ProductProvider>()
                  .setFilter(ProductFilter.lowStock);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductPage()),
              );
            },
          ),
          const SizedBox(width: 10),
          _SnapshotChip(
            tc: tc,
            value: '${summary.outOfStockCount}',
            label: t.outOfStock,
            color: tc.redInk,
            onTap: () {
              context
                  .read<ProductProvider>()
                  .setFilter(ProductFilter.lowStock);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SnapshotChip extends StatelessWidget {
  final ThemeColor tc;
  final String value;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _SnapshotChip({
    required this.tc,
    required this.value,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final valueColor = color ?? tc.ink;
    final borderColor = tc.line;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minWidth: 108),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: borderColor),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: valueColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            CustomText(
              label,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color ?? tc.ink3,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final ThemeColor tc;
  final String title;
  final VoidCallback onViewAll;

  const _SectionHeader({required this.tc, required this.title, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(title, fontSize: 15.5, fontWeight: FontWeight.w700, color: tc.ink),
        GestureDetector(
          onTap: onViewAll,
          child: Text(
            AppLocalizations.of(context)!.viewAll,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: tc.accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _TopSellingRow extends StatelessWidget {
  final ThemeColor tc;
  final AppLocalizations t;
  final TopSellingProduct product;
  final int rank;
  final VoidCallback onTap;

  const _TopSellingRow({
    required this.tc,
    required this.t,
    required this.product,
    required this.rank,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final stockColor = product.currentStock < 0
        ? tc.redInk
        : product.currentStock == 0
            ? tc.amberInk
            : tc.emInk;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tc.iconSq,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                '$rank',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: tc.ink3,
                ),
              ),
            ),
            const SizedBox(width: 11),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 40,
                height: 40,
                child: product.image != null && product.image!.isNotEmpty
                    ? Image.network(
                        product.image!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: tc.iconSq,
                          child: Icon(Icons.inventory_2_outlined,
                              size: 18, color: tc.ink3),
                        ),
                      )
                    : Container(
                        color: tc.iconSq,
                        child: Icon(Icons.inventory_2_outlined,
                            size: 18, color: tc.ink3),
                      ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    product.name,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: tc.ink,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  CustomText(
                    product.sku ?? '',
                    fontSize: 11,
                    color: tc.ink3,
                    fontFamily: 'monospace',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${product.totalQuantitySold} ${t.soldSuffix}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: tc.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '${t.stockLabel} ${product.currentStock}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: stockColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockRow extends StatelessWidget {
  final ThemeColor tc;
  final LowStockProduct product;
  final VoidCallback onTap;

  const _LowStockRow({required this.tc, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = product.isOutOfStock ? tc.redInk : tc.amberInk;
    final bg = product.isOutOfStock
        ? tc.redInk.withValues(alpha: 0.10)
        : tc.amberInk.withValues(alpha: 0.12);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: product.image != null && product.image!.isNotEmpty
                        ? Image.network(
                            product.image!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: tc.iconSq,
                              child: Icon(Icons.inventory_2_outlined,
                                  size: 16, color: tc.ink3),
                            ),
                          )
                        : Container(
                            color: tc.iconSq,
                            child: Icon(Icons.inventory_2_outlined,
                                size: 16, color: tc.ink3),
                          ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        product.name,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: tc.ink,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 1),
                      CustomText(
                        product.sku ?? '',
                        fontSize: 11,
                        color: tc.ink3,
                        fontFamily: 'monospace',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    '${product.currentStock} / ${product.minStockLevel}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.chip),
              child: SizedBox(
                height: 5,
                child: Stack(
                  children: [
                    Container(color: tc.iconSq),
                    FractionallySizedBox(
                      widthFactor: product.progress,
                      child: Container(color: color),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  final ThemeColor tc;
  final String text;

  const _InlineEmpty({required this.tc, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 32, color: tc.ink3),
          const SizedBox(height: 10),
          CustomText(text, fontSize: 13, color: tc.ink3),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ThemeColor tc;
  final String message;
  final VoidCallback onRetry;

  const _EmptyState({required this.tc, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 40, color: tc.ink3),
            const SizedBox(height: 12),
            CustomText(message, fontSize: 14, color: tc.ink2, align: TextAlign.center),
            const SizedBox(height: 20),
            CustomButton(
              height: 46,
              widthpadding: 24,
              buttonColor: tc.accent,
              splashColor: tc.accent.withValues(alpha: 0.85),
              textColor: Colors.white,
              splashTextColor: Colors.white,
              text: 'Retry',
              fontSize: 15,
              borderRadius: AppRadius.button,
              animationDuration: const Duration(milliseconds: 120),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

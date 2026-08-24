import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_loader.dart';
import '../../shared/widgets/custom_search_field.dart';
import 'sale_detail_page.dart';
import 'sale_model.dart';
import 'sales_history_provider.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class SalesHistoryPage extends StatefulWidget {
  const SalesHistoryPage({super.key});

  @override
  State<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends State<SalesHistoryPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  SalesHistoryProvider? _provider;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _provider = context.read<SalesHistoryProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.startAutoRefresh();
      _provider!.loadSales(isRefresh: true);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _provider!.loadSales();
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _provider!.setSearch(value);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchCtrl.dispose();
    _debounce?.cancel();
    _provider?.disposeSync();
    super.dispose();
  }

  void _openDetail(SaleEntity sale) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SaleDetailPage(sale: sale)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: tc.bg,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SalesHistoryHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  14,
                  AppSpacing.gutter,
                  0,
                ),
                child: Column(
                  children: [
                    CustomSearchField(
                      height: 46,
                      hintText: 'Search',
                      controller: _searchCtrl,
                      onChanged: _onSearchChanged,
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<SalesHistoryProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.sales.isEmpty) {
                      return const Center(child: CustomLoader());
                    }

                    if (prov.sales.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 44,
                              color: tc.ink3,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No sales found',
                              style: AppText.meta.copyWith(color: tc.ink3),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadSales(isRefresh: true),
                      child: ListView.builder(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          4,
                          AppSpacing.gutter,
                          20,
                        ),
                        itemCount: prov.sales.length,
                        itemBuilder: (ctx, i) {
                          final sale = prov.sales[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _SaleCard(
                              sale: sale,
                              onTap: () => _openDetail(sale),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _SalesHistoryHeader extends StatelessWidget {
  const _SalesHistoryHeader();

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        14,
        AppSpacing.gutter,
        14,
      ),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(bottom: BorderSide(color: tc.line, width: 1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: SvgPicture.asset(
              'assets/icons/angle-left.svg',
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(tc.ink, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Sales History',
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sale card ────────────────────────────────────────────────────────────────

class _SaleCard extends StatelessWidget {
  final SaleEntity sale;
  final VoidCallback onTap;

  const _SaleCard({required this.sale, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 15, 14, 15),
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: tc.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A101214),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sale.referenceNo ?? '—',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          sale.saleDate,
                          sale.customerName ?? 'Walk-in',
                          sale.cashierName,
                        ].whereType<String>().join(' · '),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: tc.ink3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tc.iconSq,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      border: Border.all(color: tc.line),
                    ),
                    child: Icon(
                      Icons.visibility_outlined,
                      size: 16,
                      color: tc.ink2,
                    ),
                  ),
                ),
              ],
            ),

            // Status pills
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Row(
                children: [
                  _PaymentPill(status: sale.paymentStatus),
                  const SizedBox(width: 8),
                  _StatusPill(status: sale.status),
                ],
              ),
            ),

            // Footer
            Container(
              margin: const EdgeInsets.only(top: 13),
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tc.line2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      color: tc.ink3,
                    ),
                  ),
                  Text(
                    _fmt(sale.grandTotal),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: tc.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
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

String _fmt(double v) {
  return v.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

// ─── Status pills ─────────────────────────────────────────────────────────────

class _PaymentPill extends StatelessWidget {
  final SalePaymentStatus status;

  const _PaymentPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    Color bg;
    Color textColor;

    switch (status) {
      case SalePaymentStatus.unpaid:
        bg = tc.redInk.withValues(alpha: 0.10);
        textColor = tc.redInk;
        break;
      case SalePaymentStatus.partial:
        bg = tc.amberBg;
        textColor = tc.amberInk;
        break;
      case SalePaymentStatus.paid:
        bg = tc.emBg;
        textColor = tc.emInk;
        break;
    }

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      alignment: Alignment.center,
      child: Text(
        status.label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final SaleStatus status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    Color bg;
    Color textColor;

    switch (status) {
      case SaleStatus.completed:
        bg = tc.emBg;
        textColor = tc.emInk;
        break;
      case SaleStatus.voided:
      case SaleStatus.cancelled:
        bg = tc.redInk.withValues(alpha: 0.10);
        textColor = tc.redInk;
        break;
      case SaleStatus.draft:
        bg = tc.iconSq;
        textColor = tc.ink2;
        break;
    }

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      alignment: Alignment.center,
      child: Text(
        status.label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

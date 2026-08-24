import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_loader.dart';
import 'create_purchase_sheet.dart';
import 'purchase_detail_page.dart';
import 'purchase_model.dart';
import 'purchase_provider.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class PurchasesPage extends StatefulWidget {
  const PurchasesPage({super.key});

  @override
  State<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends State<PurchasesPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  PurchaseProvider? _provider;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _provider = context.read<PurchaseProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.startSyncListener();
      _provider!.loadPurchases(isRefresh: true);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _provider!.loadPurchases();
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

  // ── Navigation ──────────────────────────────────────────────────────────────

  void _openNew() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: _provider!,
        child: const CreatePurchaseSheet(),
      ),
    );
  }

  Future<void> _openDetail(PurchaseOrderEntity order) async {
    final result = await Navigator.push<PurchaseOrderEntity>(
      context,
      MaterialPageRoute(builder: (_) => PurchaseDetailPage(order: order)),
    );
    if (result != null && mounted) {
      _provider!.updateOrder(result);
    }
  }

  // ── Options sheet ───────────────────────────────────────────────────────────

  void _showOptions(PurchaseOrderEntity order) {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _OptionsSheet(
        order: order,
        onViewDetail: () {
          Navigator.pop(context);
          _openDetail(order);
        },
        onEdit: order.status == PurchaseStatus.draft
            ? () {
                Navigator.pop(context);
                _openEdit(order);
              }
            : null,
        onCancel: () {
          Navigator.pop(context);
          _confirmCancel(order);
        },
      ),
    );
  }

  Future<void> _openEdit(PurchaseOrderEntity order) async {
    final tc = ThemeColor.instance..update(context);
    final id = order.id;

    var fullOrder = order;
    final cached = id != null ? _provider!.getLocalOrder(id) : null;
    if (cached != null && cached.items.isNotEmpty) {
      // Already fetched and saved to Hive before — show it instantly.
      fullOrder = cached;
    } else if (id != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CustomLoader()),
      );
      final fetched = await _provider!.fetchOrderDetail(id);
      if (!mounted) return;
      Navigator.pop(context);
      if (fetched != null) fullOrder = fetched;
    }

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: _provider!,
        child: CreatePurchaseSheet(existing: fullOrder),
      ),
    );
  }

  Future<void> _confirmCancel(PurchaseOrderEntity order) async {
    final tc = ThemeColor.instance..update(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tc.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: Text(
          'Cancel Purchase Order',
          style: AppText.rowTitle.copyWith(color: tc.ink),
        ),
        content: Text(
          'Are you sure you want to cancel ${order.referenceNo ?? 'this order'}?',
          style: AppText.body.copyWith(
            color: tc.ink2,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Keep', style: TextStyle(color: tc.ink2)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Cancel order', style: TextStyle(color: tc.redInk)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      _provider!.updateOrder(order.copyWith(status: PurchaseStatus.cancelled));
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: tc.bg,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PurchasesHeader(onAddNew: _openNew),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  14,
                  AppSpacing.gutter,
                  0,
                ),
                child: Column(
                  children: [
                    _SearchBar(
                      controller: _searchCtrl,
                      tc: tc,
                      onChanged: _onSearchChanged,
                    ),
                    const SizedBox(height: 12),
                    Consumer<PurchaseProvider>(
                      builder: (_, prov, _) => _FilterChipsRow(
                        current: prov.statusFilter,
                        allCount: prov.allCount,
                        draftCount: prov.draftCount,
                        orderedCount: prov.orderedCount,
                        receivedCount: prov.receivedCount,
                        completedCount: prov.completedCount,
                        cancelledCount: prov.cancelledCount,
                        onChanged: prov.setFilter,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<PurchaseProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.orders.isEmpty) {
                      return const Center(child: CustomLoader());
                    }

                    if (prov.orders.isEmpty) {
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
                              'No purchase orders found',
                              style: AppText.meta.copyWith(color: tc.ink3),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadPurchases(isRefresh: true),
                      child: ListView.builder(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          4,
                          AppSpacing.gutter,
                          20 + bottom,
                        ),
                        itemCount: prov.orders.length,
                        itemBuilder: (ctx, i) {
                          final order = prov.orders[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _PoCard(
                              order: order,
                              onTap: () => _openDetail(order),
                              onOptions: () => _showOptions(order),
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

// ─── Header (supplier style) ──────────────────────────────────────────────────

class _PurchasesHeader extends StatelessWidget {
  final VoidCallback onAddNew;

  const _PurchasesHeader({required this.onAddNew});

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
              'Purchases',
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),
          GestureDetector(
            onTap: onAddNew,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: tc.accent,
                borderRadius: BorderRadius.circular(AppRadius.chip),                
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Add New',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Search bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ThemeColor tc;
  final ValueChanged<String> onChanged;

  const _SearchBar({
    required this.controller,
    required this.tc,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: tc.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tc.line),       
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(Icons.search_rounded, size: 18, color: tc.ph),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                color: tc.ink,
                letterSpacing: -0.1,
              ),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: tc.ph,
                  letterSpacing: -0.1,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: 14),
        ],
      ),
    );
  }
}

// ─── Filter chips row ─────────────────────────────────────────────────────────

class _FilterChipsRow extends StatelessWidget {
  final String current;
  final int allCount;
  final int draftCount;
  final int orderedCount;
  final int receivedCount;
  final int completedCount;
  final int cancelledCount;
  final void Function(String) onChanged;

  const _FilterChipsRow({
    required this.current,
    required this.allCount,
    required this.draftCount,
    required this.orderedCount,
    required this.receivedCount,
    required this.completedCount,
    required this.cancelledCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    final items = [
      ('all', 'All', allCount),
      ('draft', 'Draft', draftCount),
      ('ordered', 'Ordered', orderedCount),
      ('received', 'Received', receivedCount),
      ('completed', 'Completed', completedCount),
      ('cancelled', 'Cancelled', cancelledCount),
    ];

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (value, label, count) = items[i];
          final isActive = current == value;
          return GestureDetector(
            onTap: () => onChanged(value),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isActive ? tc.ink : tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.chip),
                border: isActive ? null : Border.all(color: tc.chipLine),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : tc.ink2,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isActive
                          ? Colors.white.withValues(alpha: 0.55)
                          : tc.ph,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── PO Card ─────────────────────────────────────────────────────────────────

class _PoCard extends StatelessWidget {
  final PurchaseOrderEntity order;
  final VoidCallback onTap;
  final VoidCallback onOptions;

  const _PoCard({
    required this.order,
    required this.onTap,
    required this.onOptions,
  });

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
                        order.referenceNo ?? '—',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          order.purchaseDate,
                          order.supplierName,                         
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
                  onTap: onOptions,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tc.iconSq,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                      border: Border.all(color: tc.line),
                    ),
                    child: Center(
                      child: _ThreeDotsIcon(color: tc.ink3),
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
                  _StatusPill(status: order.status),
                  const SizedBox(width: 8),
                  _PaymentPill(status: order.paymentStatus),
                ],
              ),
            ),

            // Financial footer
            Container(
              margin: const EdgeInsets.only(top: 13),
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tc.line2)),
              ),
              child: Row(
                children: [
                  _FinancialCell(
                    label: 'Total',
                    value: order.total,
                    color: tc.ink,
                    align: CrossAxisAlignment.start,
                  ),
                  const Spacer(),
                  _FinancialCell(
                    label: 'Paid',
                    value: order.paid,
                    color: tc.ink2,
                    align: CrossAxisAlignment.center,
                  ),
                  const Spacer(),
                  _FinancialCell(
                    label: 'Due',
                    value: order.due,
                    color: tc.redInk,
                    align: CrossAxisAlignment.end,
                    bold: true,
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

class _FinancialCell extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final CrossAxisAlignment align;
  final bool bold;

  const _FinancialCell({
    required this.label,
    required this.value,
    required this.color,
    required this.align,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance;
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: tc.ink3),
        ),
        const SizedBox(height: 2),
        Text(
          _fmt(value),
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  String _fmt(double v) {
    if (v == v.truncateToDouble()) {
      return v.toStringAsFixed(2).replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]},',
          );
    }
    return v.toStringAsFixed(2);
  }
}

// ─── Status pills ─────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final PurchaseStatus status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    Color bg;
    Color textColor;
    Border? border;

    switch (status) {
      case PurchaseStatus.cancelled:
        bg = tc.redInk.withValues(alpha: 0.10);
        textColor = tc.redInk;
        border = null;
        break;
      case PurchaseStatus.draft:
        bg = tc.surface;
        textColor = tc.ink2;
        border = Border.all(color: tc.chipLine);
        break;
      case PurchaseStatus.ordered:
        bg = tc.retailInk.withValues(alpha: 0.10);
        textColor = tc.retailInk;
        border = null;
        break;
      case PurchaseStatus.received:
        bg = tc.emBg;
        textColor = tc.emInk;
        border = null;
        break;
      case PurchaseStatus.completed:
        bg = tc.vipInk.withValues(alpha: 0.10);
        textColor = tc.vipInk;
        border = null;
        break;
    }

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: border,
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

class _PaymentPill extends StatelessWidget {
  final PaymentStatus status;

  const _PaymentPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    Color bg;
    Color textColor;

    switch (status) {
      case PaymentStatus.unpaid:
        bg = tc.redInk.withValues(alpha: 0.10);
        textColor = tc.redInk;
        break;
      case PaymentStatus.partial:
        bg = tc.amberBg;
        textColor = tc.amberInk;
        break;
      case PaymentStatus.paid:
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

// ─── Three dots icon ─────────────────────────────────────────────────────────

class _ThreeDotsIcon extends StatelessWidget {
  final Color color;

  const _ThreeDotsIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (i) => Padding(
          padding: EdgeInsets.only(bottom: i < 2 ? 3 : 0),
          child: Container(
            width: 3.4,
            height: 3.4,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

// ─── Options sheet ────────────────────────────────────────────────────────────

class _OptionsSheet extends StatelessWidget {
  final PurchaseOrderEntity order;
  final VoidCallback onViewDetail;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;

  const _OptionsSheet({
    required this.order,
    required this.onViewDetail,
    this.onEdit,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    final showCancel = order.status == PurchaseStatus.draft ||
        order.status == PurchaseStatus.ordered;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottom + 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 38,
            height: 5,
            decoration: BoxDecoration(
              color: tc.isDark
                  ? const Color(0x33FFFFFF)
                  : const Color(0x22000000),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
          ),
          const SizedBox(height: 14),

          // Context card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.tile),             
            ),
            child: Row(
              children: [
                _StatusIcon(status: order.status, tc: tc),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.referenceNo ?? '—',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.supplierName ?? '—'} · ${order.status.label} · ${order.paymentStatus.label}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: tc.ink3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),

          // Actions card
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.tile),            
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ActionRow(
                  icon: Icons.remove_red_eye_outlined,
                  label: 'View Details',
                  iconColor: tc.ink2,
                  textColor: tc.ink,
                  tc: tc,
                  onTap: onViewDetail,
                  showDivider: onEdit != null || showCancel,
                ),
                if (onEdit != null)
                  _ActionRow(
                    icon: Icons.edit_outlined,
                    label: 'Edit',
                    iconColor: tc.ink2,
                    textColor: tc.ink,
                    tc: tc,
                    onTap: onEdit,
                    showDivider: showCancel,
                  ),
                if (showCancel) ...[
                  _ActionRow(
                    icon: Icons.cancel_outlined,
                    label: 'Cancel',
                    iconColor: tc.redInk,
                    textColor: tc.redInk,
                    tc: tc,
                    onTap: onCancel,
                    showDivider: false,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 9),

          // Dismiss button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.tile),               
              ),
              alignment: Alignment.center,
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: tc.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  final PurchaseStatus status;
  final ThemeColor tc;

  const _StatusIcon({required this.status, required this.tc});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color iconColor;
    IconData icon;

    switch (status) {
      case PurchaseStatus.cancelled:
        bg = tc.redInk.withValues(alpha: 0.10);
        iconColor = tc.redInk;
        icon = Icons.cancel_outlined;
        break;
      case PurchaseStatus.draft:
        bg = tc.iconSq;
        iconColor = tc.ink2;
        icon = Icons.description_outlined;
        break;
      case PurchaseStatus.ordered:
        bg = tc.retailInk.withValues(alpha: 0.10);
        iconColor = tc.retailInk;
        icon = Icons.shopping_bag_outlined;
        break;
      case PurchaseStatus.received:
        bg = tc.emBg;
        iconColor = tc.emInk;
        icon = Icons.check_circle_outline_rounded;
        break;
      case PurchaseStatus.completed:
        bg = tc.vipInk.withValues(alpha: 0.10);
        iconColor = tc.vipInk;
        icon = Icons.task_alt_rounded;
        break;
    }

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: iconColor, size: 18),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final ThemeColor tc;
  final VoidCallback? onTap;
  final bool showDivider;

  const _ActionRow({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.tc,
    required this.onTap,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Icon(icon, size: 19, color: iconColor),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(color: tc.line2, height: 1, thickness: 1, indent: 48),
      ],
    );
  }
}

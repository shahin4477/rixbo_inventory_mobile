import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import 'purchase_model.dart';
import 'purchase_provider.dart';
import 'purchase_repository.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class PurchaseDetailPage extends StatefulWidget {
  final PurchaseOrderEntity order;

  const PurchaseDetailPage({super.key, required this.order});

  @override
  State<PurchaseDetailPage> createState() => _PurchaseDetailPageState();
}

class _PurchaseDetailPageState extends State<PurchaseDetailPage> {
  late PurchaseOrderEntity _order;
  int _tab = 0; // 0=Items, 1=Payments, 2=Returns
  bool _isLoadingDetail = false;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _fetchFullDetail();
  }

  Future<void> _fetchFullDetail() async {
    final id = _order.id;
    if (id == null) return;
    setState(() => _isLoadingDetail = true);
    try {
      final full = await PurchaseRepository().fetchSinglePurchase(id);
      if (full != null && mounted) {
        setState(() => _order = full);
      }
    } finally {
      if (mounted) setState(() => _isLoadingDetail = false);
    }
  }

  // ── Sheet: Receive Goods ────────────────────────────────────────────────────

  void _showReceiveSheet() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ReceiveGoodsSheet(
        order: _order,
        tc: tc,
        onConfirm: (receivingItems) async {
          Navigator.pop(context);
          final provider = context.read<PurchaseProvider>();
          final updated =
              await provider.receivePurchase(_order, receivingItems);
          if (updated != null && mounted) {
            setState(() => _order = updated);
          }
        },
      ),
    );
  }

  // ── Sheet: Record Payment ───────────────────────────────────────────────────

  void _showPaymentSheet() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _RecordPaymentSheet(
        order: _order,
        tc: tc,
        onConfirm: (payment) async {
          Navigator.pop(context);
          final provider = context.read<PurchaseProvider>();
          final updated = await provider.recordPayment(_order, payment);
          if (updated != null && mounted) {
            setState(() => _order = updated);
          }
        },
      ),
    );
  }

  // ── Cancel confirm ──────────────────────────────────────────────────────────

  Future<void> _confirmCancel() async {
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
          'Are you sure you want to cancel ${_order.referenceNo}?',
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
      final provider = context.read<PurchaseProvider>();
      final ok = await provider.cancelPurchase(_order);
      if (ok && mounted) {
        setState(() {
          _order = _order.copyWith(status: PurchaseStatus.cancelled);
        });
      }
    }
  }

  // ── Save & mark as ordered (draft) ──────────────────────────────────────────

  Future<void> _saveAndMarkOrdered() async {
    final provider = context.read<PurchaseProvider>();
    final updated = await provider.updatePurchase(_order, 'ordered');
    if (updated != null && mounted) {
      setState(() => _order = updated);
    }
  }

  // ── Back: pop with updated order ────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _order);
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: tc.bg,
          body: Column(
            children: [
              // Sticky header
              _buildHeader(tc, top),

              if (_isLoadingDetail)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: tc.accent,
                  backgroundColor: tc.line,
                ),

              // Scrollable body
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    18,
                    AppSpacing.gutter,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        _order.referenceNo ?? '—',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: tc.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_order.supplierName ?? '—'} · ${_order.purchaseDate ?? '—'}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13.5,
                          color: tc.ink3,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Status badges
                      Row(
                        children: [
                          _StatusBadge(status: _order.status),
                          const SizedBox(width: 8),
                          _PaymentBadge(status: _order.paymentStatus),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Order info card
                      _buildInfoCard(tc),

                      const SizedBox(height: 20),

                      // Tabs
                      _buildTabs(tc),

                      const SizedBox(height: 14),

                      // Tab content: Items
                      if (_tab == 0) ...[
                        ..._order.items.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ItemCard(item: item, order: _order, tc: tc),
                          ),
                        ),
                        if (_order.items.isEmpty)
                          Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: tc.surface,
                              borderRadius: BorderRadius.circular(AppRadius.tile),
                              border: Border.all(color: tc.line),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'No items',
                              style: AppText.meta.copyWith(color: tc.ph),
                            ),
                          ),
                      ],

                      // Tab content: Payments
                      if (_tab == 1) ...[
                        if (_order.payments.isEmpty)
                          Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: tc.surface,
                              borderRadius: BorderRadius.circular(AppRadius.tile),
                              border: Border.all(color: tc.line),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'No payments recorded',
                              style: AppText.meta.copyWith(color: tc.ph),
                            ),
                          )
                        else
                          ..._order.payments.map(
                            (p) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PaymentCard(payment: p, tc: tc),
                            ),
                          ),
                      ],

                      // Tab content: Returns
                      if (_tab == 2) ...[
                        Container(
                          height: 60,
                          decoration: BoxDecoration(
                            color: tc.surface,
                            borderRadius: BorderRadius.circular(AppRadius.tile),
                            border: Border.all(color: tc.line),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'No returns',
                            style: AppText.meta.copyWith(color: tc.ph),
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      // Financials
                      Text(
                        'FINANCIALS',
                        style: AppText.label.copyWith(color: tc.ink3),
                      ),
                      const SizedBox(height: 8),
                      _buildFinancials(tc),

                      SizedBox(height: 100 + bottom),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky CTA
          bottomSheet: _buildCta(tc, bottom),
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader(ThemeColor tc, double top) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, top + 12, 16, 12),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(bottom: BorderSide(color: tc.line)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context, _order),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.chip),
                border: Border.all(color: tc.chipLine),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x05101214),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left, size: 18, color: tc.ink),
                  Text(
                    _order.referenceNo ?? '—',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          // Action icon for received status (shows a + payment button)
          if (_order.status == PurchaseStatus.received &&
              _order.paymentStatus != PaymentStatus.paid)
            GestureDetector(
              onTap: _showPaymentSheet,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tc.emInk,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14101214),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 18),
              ),
            ),
        ],
      ),
    );
  }

  // ── Info card ────────────────────────────────────────────────────────────────

  Widget _buildInfoCard(ThemeColor tc) {
    final rows = <_InfoEntry>[
      _InfoEntry('Date', _order.purchaseDate),
      if (_order.expectedDelivery != null)
        _InfoEntry('Expected delivery', _order.expectedDelivery),
      if (_order.orderedAt != null)
        _InfoEntry('Ordered at', _order.orderedAt),
      if (_order.receivedAt != null)
        _InfoEntry('Received at', _order.receivedAt),
      _InfoEntry('Supplier', _order.supplierName),
      if (_order.notes != null && _order.notes!.isNotEmpty)
        _InfoEntry('Notes', _order.notes, multiline: true),
    ];

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'ORDER INFO',
              style: AppText.label.copyWith(color: tc.ink3),
            ),
          ),
          ...rows.asMap().entries.map((e) {
            final entry = e.value;
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tc.line2)),
              ),
              child: entry.multiline
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.label,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            color: tc.ink3,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          entry.value ?? '—',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: tc.ink,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.label,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13.5,
                            color: tc.ink3,
                          ),
                        ),
                        Text(
                          entry.value ?? '—',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: tc.ink,
                          ),
                        ),
                      ],
                    ),
            );
          }),
        ],
      ),
    );
  }

  // ── Tabs ─────────────────────────────────────────────────────────────────────

  Widget _buildTabs(ThemeColor tc) {
    final tabs = [
      ('Items', _order.items.length),
      ('Payments', _order.payments.length),
      ('Returns', 0),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tc.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        children: tabs.asMap().entries.map((e) {
          final idx = e.key;
          final label = e.value.$1;
          final count = e.value.$2;
          final active = _tab == idx;
          return GestureDetector(
            onTap: () => setState(() => _tab = idx),
            child: Container(
              padding: const EdgeInsets.only(bottom: 11, right: 22),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: active ? tc.accent : Colors.transparent,
                    width: 2.5,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.5,
                      fontWeight:
                          active ? FontWeight.w700 : FontWeight.w600,
                      color: active ? tc.accent : tc.ink3,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    height: 19,
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      color: active
                          ? tc.accent.withValues(alpha: 0.12)
                          : tc.iconSq,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: active ? tc.accent : tc.ink3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Financials card ──────────────────────────────────────────────────────────

  Widget _buildFinancials(ThemeColor tc) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        children: [
          _FinRow(
            label: 'Sub total',
            value: _order.subTotal,
            tc: tc,
            bold: false,
          ),
          Divider(color: tc.line2, height: 1),
          _FinRow(
            label: 'Total',
            value: _order.total,
            tc: tc,
            bold: true,
            valueFontSize: 15,
          ),
          _FinRow(
            label: 'Paid',
            value: _order.paid,
            tc: tc,
            bold: false,
            valueColor: tc.emInk,
          ),
          Divider(color: tc.line2, height: 1),
          _FinRow(
            label: 'Due',
            value: _order.due,
            tc: tc,
            bold: true,
            valueColor: tc.redInk,
            valueFontSize: 16,
          ),
        ],
      ),
    );
  }

  // ── CTA ──────────────────────────────────────────────────────────────────────

  Widget _buildCta(ThemeColor tc, double bottom) {
    final status = _order.status;
    final payStatus = _order.paymentStatus;

    if (status == PurchaseStatus.cancelled) {
      return const SizedBox.shrink();
    }

    if (status == PurchaseStatus.draft) {
      return Container(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter, 14, AppSpacing.gutter, bottom + 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tc.bg.withValues(alpha: 0),
              tc.bg,
            ],
            stops: const [0, 0.32],
          ),
        ),
        child: _CtaButton(
          label: 'Save & Mark as Ordered',
          icon: Icons.arrow_upward_rounded,
          color: tc.accent,
          onTap: _saveAndMarkOrdered,
        ),
      );
    }

    if (status == PurchaseStatus.completed) {
      return const SizedBox.shrink();
    }

    if (status == PurchaseStatus.received) {
      if (payStatus == PaymentStatus.paid) return const SizedBox.shrink();
      return Container(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter, 14, AppSpacing.gutter, bottom + 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tc.bg.withValues(alpha: 0),
              tc.bg,
            ],
            stops: const [0, 0.32],
          ),
        ),
        child: _CtaButton(
          label: 'Pay',
          icon: Icons.credit_card_outlined,
          color: tc.emInk,
          onTap: _showPaymentSheet,
        ),
      );
    }

    // Ordered
    return Container(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, 14, AppSpacing.gutter, bottom + 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tc.bg.withValues(alpha: 0),
            tc.bg,
          ],
          stops: const [0, 0.32],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 13,
            child: _CtaButton(
              label: 'Receive',
              icon: Icons.download_outlined,
              color: tc.accent,
              onTap: _showReceiveSheet,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            flex: 10,
            child: _CtaButton(
              label: 'Pay',
              icon: Icons.credit_card_outlined,
              color: tc.emInk,
              onTap: _showPaymentSheet,
            ),
          ),
          const SizedBox(width: 9),
          GestureDetector(
            onTap: _confirmCancel,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tc.redInk, width: 1.5),
              ),
              child: Icon(Icons.close_rounded, color: tc.redInk, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Item card ────────────────────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  final PurchaseItemEntity item;
  final PurchaseOrderEntity order;
  final ThemeColor tc;

  const _ItemCard({
    required this.item,
    required this.order,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    final isReceived = order.status == PurchaseStatus.received ||
        order.status == PurchaseStatus.completed;
    final isPending = item.receivedQty < item.orderedQty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(
              color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName ?? '—',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                        color: tc.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.sku ?? '',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: tc.ink3,
                      ),
                    ),
                  ],
                ),
              ),
              if (isReceived)
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: tc.emBg,
                    shape: BoxShape.circle,
                  ),
                  child:
                      Icon(Icons.check, size: 13, color: tc.emInk),
                )
              else if (isPending)
                Text(
                  'Pending',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: tc.amberInk,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: isReceived
                ? [
                    _StatCol('ORDERED', item.orderedQty.toString(), tc),
                    _StatCol(
                      'RECEIVED',
                      item.receivedQty.toString(),
                      tc,
                      color: tc.emInk,
                    ),
                    _StatCol('UNIT', _fmt(item.unitCost), tc),
                    _StatCol('TOTAL', _fmt(item.lineTotal), tc),
                  ]
                : [
                    _StatCol('ORDERED', item.orderedQty.toString(), tc),
                    _StatCol('RECEIVED', item.receivedQty.toString(), tc,
                        color: tc.ink3),
                    _StatCol(
                      'REMAINING',
                      item.remainingQty.toString(),
                      tc,
                      color: tc.amberInk,
                    ),
                    _StatCol('TOTAL', _fmt(item.lineTotal), tc),
                  ],
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    return v.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

class _StatCol extends StatelessWidget {
  final String label;
  final String value;
  final ThemeColor tc;
  final Color? color;

  const _StatCol(this.label, this.value, this.tc, {this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              color: tc.ink3,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color ?? tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Payment card ─────────────────────────────────────────────────────────────

class _PaymentCard extends StatelessWidget {
  final PurchasePaymentEntity payment;
  final ThemeColor tc;

  const _PaymentCard({required this.payment, required this.tc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(
              color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tc.emBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(Icons.credit_card_outlined,
                size: 18, color: tc.emInk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _methodLabel(payment.method),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: tc.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  payment.date ?? '—',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: tc.ink3,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _fmt(payment.amount),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: tc.emInk,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    return v.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

// ─── Financial row ────────────────────────────────────────────────────────────

class _FinRow extends StatelessWidget {
  final String label;
  final double value;
  final ThemeColor tc;
  final bool bold;
  final Color? valueColor;
  final double valueFontSize;

  const _FinRow({
    required this.label,
    required this.value,
    required this.tc,
    required this.bold,
    this.valueColor,
    this.valueFontSize = 14.5,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: bold ? 14.5 : 13.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? tc.ink : tc.ink3,
            ),
          ),
          Text(
            _fmt(value),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: valueFontSize,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    return v.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

// ─── Status badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final PurchaseStatus status;

  const _StatusBadge({required this.status});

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
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 11),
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
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  final PaymentStatus status;

  const _PaymentBadge({required this.status});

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
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      alignment: Alignment.center,
      child: Text(
        status.label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

// ─── CTA button ──────────────────────────────────────────────────────────────

class _CtaButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CtaButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.28),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Info entry model ─────────────────────────────────────────────────────────

class _InfoEntry {
  final String label;
  final String? value;
  final bool multiline;

  const _InfoEntry(this.label, this.value, {this.multiline = false});
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

String _methodLabel(String? value) {
  switch (value) {
    case 'cash': return 'Cash';
    case 'bank_transfer': return 'Bank Transfer';
    case 'cheque': return 'Cheque';
    case 'mobile_banking': return 'Mobile Banking';
    default: return value ?? 'Payment';
  }
}

String _today() {
  final now = DateTime.now();
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';
}

// ─── Receive Goods Sheet ──────────────────────────────────────────────────────

class _ReceiveGoodsSheet extends StatefulWidget {
  final PurchaseOrderEntity order;
  final ThemeColor tc;
  final void Function(List<PurchaseItemEntity> items) onConfirm;

  const _ReceiveGoodsSheet({
    required this.order,
    required this.tc,
    required this.onConfirm,
  });

  @override
  State<_ReceiveGoodsSheet> createState() => _ReceiveGoodsSheetState();
}

class _ReceiveGoodsSheetState extends State<_ReceiveGoodsSheet> {
  late List<_ReceiveLine> _lines;

  @override
  void initState() {
    super.initState();
    _lines = widget.order.items.map((item) {
      return _ReceiveLine(
        item: item,
        receivingNow: item.remainingQty,
      );
    }).toList();
  }

  void _confirm() {
    final updated = _lines.map((l) {
      return l.item.copyWith(
        receivedQty: l.item.receivedQty + l.receivingNow,
      );
    }).toList();
    widget.onConfirm(updated);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final tc = widget.tc;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14101214),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.80,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: tc.isDark
                    ? const Color(0x33FFFFFF)
                    : const Color(0xFFD7D7D2),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 12, AppSpacing.gutter, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Receive Goods',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: tc.ink,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                        color: tc.iconSq, shape: BoxShape.circle),
                    child: Icon(Icons.close, size: 15, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, 10),
            child: Text(
              'Enter the quantity received for each product.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                color: tc.ink3,
                height: 1.5,
              ),
            ),
          ),

          // Items list
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, 0, AppSpacing.gutter, 0),
              child: Column(
                children: _lines.asMap().entries.map((e) {
                  final l = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReceiveLineCard(
                      line: l,
                      tc: tc,
                      onChanged: (v) =>
                          setState(() => _lines[e.key].receivingNow = v),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // CTA
          Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter, 12, AppSpacing.gutter, bottom + 14),
            child: GestureDetector(
              onTap: _confirm,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: tc.accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x16101214),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.download_outlined,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    const Text(
                      'Confirm Receipt',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiveLine {
  final PurchaseItemEntity item;
  int receivingNow;

  _ReceiveLine({required this.item, required this.receivingNow});
}

class _ReceiveLineCard extends StatelessWidget {
  final _ReceiveLine line;
  final ThemeColor tc;
  final ValueChanged<int> onChanged;

  const _ReceiveLineCard({
    required this.line,
    required this.tc,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final item = line.item;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: tc.fieldBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tc.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.productName ?? '—',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.1,
              color: tc.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.sku ?? '',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12,
              color: tc.ink3,
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              // Ordered
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ORDERED',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: tc.ink3,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.orderedQty.toString(),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: tc.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              // Already received
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ALREADY RCVD',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        color: tc.ink3,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.receivedQty.toString(),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: tc.ink3,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              // Receiving now (editable)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECEIVING NOW',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: tc.accent,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: tc.surface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: tc.accent, width: 1.5),
                      ),
                      child: TextField(
                        controller: TextEditingController(
                          text: line.receivingNow.toString(),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: tc.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v) ?? 0;
                          final maxVal = item.remainingQty;
                          onChanged(parsed.clamp(0, maxVal));
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Record Payment Sheet ─────────────────────────────────────────────────────

class _RecordPaymentSheet extends StatefulWidget {
  final PurchaseOrderEntity order;
  final ThemeColor tc;
  final void Function(PurchasePaymentEntity payment) onConfirm;

  const _RecordPaymentSheet({
    required this.order,
    required this.tc,
    required this.onConfirm,
  });

  @override
  State<_RecordPaymentSheet> createState() => _RecordPaymentSheetState();
}

class _RecordPaymentSheetState extends State<_RecordPaymentSheet> {
  late final TextEditingController _amountCtrl;
  final TextEditingController _refCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();
  String _method = 'cash';
  String _date = _today();

  static const _methods = [
    ('Cash', 'cash'),
    ('Bank Transfer', 'bank_transfer'),
    ('Cheque', 'cheque'),
    ('Mobile Banking', 'mobile_banking'),
  ];

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(
      text: widget.order.due.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    if (amount <= 0) return;
    widget.onConfirm(
      PurchasePaymentEntity(
        amount: amount,
        method: _method,
        date: _date,
        referenceNo:
            _refCtrl.text.trim().isEmpty ? null : _refCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      setState(() {
        _date =
            '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final tc = widget.tc;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14101214),
            blurRadius: 40,
            offset: Offset(0, -12),
          ),
        ],
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: tc.isDark
                    ? const Color(0x33FFFFFF)
                    : const Color(0xFFD7D7D2),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 12, AppSpacing.gutter, 4),
            child: Row(
              children: [
                Text(
                  'Record Payment',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: tc.ink,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                        color: tc.iconSq, shape: BoxShape.circle),
                    child: Icon(Icons.close, size: 15, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, 10, AppSpacing.gutter, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary strip
                  Container(
                    padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
                    decoration: BoxDecoration(
                      color: tc.iconSq,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      children: [
                        _SummaryLine(
                          label: 'Total',
                          value: widget.order.total,
                          tc: tc,
                        ),
                        const SizedBox(height: 4),
                        _SummaryLine(
                          label: 'Already paid',
                          value: widget.order.paid,
                          tc: tc,
                          valueColor: tc.emInk,
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.only(top: 8),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: tc.line)),
                          ),
                          child: _SummaryLine(
                            label: 'Due',
                            value: widget.order.due,
                            tc: tc,
                            bold: true,
                            valueColor: tc.redInk,
                            valueFontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Amount
                  _PayLabel('Amount', required: true),
                  const SizedBox(height: 7),
                 Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: tc.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: tc.accent, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: tc.accent.withValues(alpha: 0.10),
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _amountCtrl,
                    textAlignVertical: TextAlignVertical.center, // <-- Add this
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                    ],
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: tc.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 12), // <-- Change this
                    ),
                  ),
                ),

                  const SizedBox(height: 16),

                  // Payment method
                  _PayLabel('Payment method', required: true),
                  const SizedBox(height: 7),
                  _methodDropdown(tc),

                  const SizedBox(height: 16),

                  // Payment date
                  _PayLabel('Payment date', required: true),
                  const SizedBox(height: 7),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: tc.fieldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: tc.line),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _date,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: tc.ink,
                              ),
                            ),
                          ),
                          Icon(Icons.calendar_today_outlined,
                              size: 16, color: tc.ink3),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Reference no
                  _PayLabel('Reference no'),
                  const SizedBox(height: 7),
                  _textField(
                    controller: _refCtrl,
                    hint: 'Cheque number / transaction ID',
                    tc: tc,
                  ),

                  const SizedBox(height: 16),

                  // Notes
                  _PayLabel('Notes'),
                  const SizedBox(height: 7),
                  Container(
                    decoration: BoxDecoration(
                      color: tc.fieldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tc.line),
                    ),
                    child: TextField(
                      controller: _notesCtrl,
                      minLines: 2,
                      maxLines: 3,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        color: tc.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Optional',
                        hintStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          color: tc.ph,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          // CTA
          Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.gutter, 8, AppSpacing.gutter,
                keyboard > 0 ? keyboard + 8 : bottom + 14),
            child: GestureDetector(
              onTap: _submit,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: tc.accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x16101214),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.credit_card_outlined,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    const Text(
                      'Record Payment',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodDropdown(ThemeColor tc) {
    final label = _methods
        .firstWhere((m) => m.$2 == _method, orElse: () => _methods.first)
        .$1;
    return GestureDetector(
      onTap: () async {
        final picked = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: Colors.transparent,
          barrierColor: tc.sheetBarrierColor,
          builder: (_) => _MethodPicker(tc: tc, methods: _methods, selected: _method),
        );
        if (picked != null) setState(() => _method = picked);
      },
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tc.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tc.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: tc.ink,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, size: 18, color: tc.ink3),
          ],
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required ThemeColor tc,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: tc.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tc.line),
      ),
      child: TextField(
        controller: controller,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          color: tc.ink,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: tc.ph,
          ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final double value;
  final ThemeColor tc;
  final bool bold;
  final Color? valueColor;
  final double valueFontSize;

  const _SummaryLine({
    required this.label,
    required this.value,
    required this.tc,
    this.bold = false,
    this.valueColor,
    this.valueFontSize = 14.5,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: bold ? 14.5 : 13.5,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            color: bold ? tc.ink : tc.ink3,
          ),
        ),
        Text(
          _fmt(value),
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: valueFontSize,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? tc.ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  String _fmt(double v) {
    return v.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

class _PayLabel extends StatelessWidget {
  final String text;
  final bool required;

  const _PayLabel(this.text, {this.required = false});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance;
    return RichText(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: tc.ink,
        ),
        children: required
            ? [TextSpan(text: ' *', style: TextStyle(color: tc.redInk))]
            : null,
      ),
    );
  }
}

class _MethodPicker extends StatelessWidget {
  final ThemeColor tc;
  final List<(String, String)> methods; // (label, value)
  final String selected; // API value

  const _MethodPicker({
    required this.tc,
    required this.methods,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      padding: EdgeInsets.fromLTRB(0, 10, 0, bottom + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 5,
            decoration: BoxDecoration(
              color: tc.isDark
                  ? const Color(0x33FFFFFF)
                  : const Color(0xFFD7D7D2),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Text(
              'Payment Method',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: tc.ink,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...methods.map((m) {
            final isSelected = m.$2 == selected;
            return InkWell(
              onTap: () => Navigator.pop(context, m.$2),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: tc.line2)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        m.$1,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: tc.ink,
                        ),
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_rounded, size: 18, color: tc.accent),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

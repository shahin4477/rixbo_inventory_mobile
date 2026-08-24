import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_toaster.dart';
import 'sale_model.dart';
import 'sales_history_repository.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class SaleDetailPage extends StatefulWidget {
  final SaleEntity sale;

  const SaleDetailPage({super.key, required this.sale});

  @override
  State<SaleDetailPage> createState() => _SaleDetailPageState();
}

class _SaleDetailPageState extends State<SaleDetailPage> {
  late SaleEntity _sale;
  bool _isLoadingDetail = false;

  @override
  void initState() {
    super.initState();
    _sale = widget.sale;
    _fetchFullDetail();
  }

  Future<void> _fetchFullDetail() async {
    final id = _sale.id;
    if (id == null) return;
    setState(() => _isLoadingDetail = true);
    try {
      final full = await SalesHistoryRepository().fetchSingleSale(id);
      if (full != null && mounted) {
        setState(() => _sale = full);
      }
    } finally {
      if (mounted) setState(() => _isLoadingDetail = false);
    }
  }

  String _buildReceiptText() {
    final buffer = StringBuffer()
      ..writeln(_sale.referenceNo ?? '—')
      ..writeln(_sale.saleDate ?? '')
      ..writeln('Branch: ${_sale.branchName ?? '—'}')
      ..writeln('Cashier: ${_sale.cashierName ?? '—'}')
      ..writeln('Customer: ${_sale.customerName ?? 'Walk-in'}')
      ..writeln('------------------------------')
      ..writeln('ITEMS');
    for (final item in _sale.items) {
      buffer
        ..writeln('${item.productName ?? '—'} (${item.sku ?? '—'})')
        ..writeln(
            '  Qty ${item.quantity} × ${_fmt(item.unitPrice)} = ${_fmt(item.lineTotal)}');
    }
    buffer
      ..writeln('------------------------------')
      ..writeln('Subtotal: ${_fmt(_sale.subtotal)}')
      ..writeln('Tax: ${_fmt(_sale.taxAmount)}')
      ..writeln('Grand Total: ${_fmt(_sale.grandTotal)}')
      ..writeln('Paid: ${_fmt(_sale.paidAmount)}');
    if (_sale.payments.isNotEmpty) {
      buffer
        ..writeln('------------------------------')
        ..writeln('PAYMENTS');
      for (final p in _sale.payments) {
        buffer.writeln(
            '${p.methodLabel ?? p.method ?? 'Payment'}: ${_fmt(p.amount)}');
      }
    }
    return buffer.toString();
  }

  void _showPrintSheet() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ReceiptOptionsSheet(
        referenceNo: _sale.referenceNo,
        onDownload: () async {
          Navigator.pop(context);
          await _downloadReceipt();
        },
      ),
    );
  }

  Future<void> _downloadReceipt() async {
    final bytes = Uint8List.fromList(utf8.encode(_buildReceiptText()));
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Receipt',
        fileName: '${_sale.referenceNo ?? 'receipt'}.txt',
        type: FileType.any,
        bytes: bytes,
      );
      if (!mounted) return;
      if (path != null) {
        AppToaster.success('Receipt downloaded');
      }
    } catch (_) {
      if (mounted) AppToaster.error('Failed to download receipt');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: tc.bg,
      body: Column(
        children: [
          _buildHeader(tc, top),

          if (_isLoadingDetail)
            LinearProgressIndicator(
              minHeight: 2,
              color: tc.accent,
              backgroundColor: tc.line,
            ),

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
                  Text(
                    _sale.referenceNo ?? '—',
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
                    _sale.saleDate ?? '—',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      color: tc.ink3,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      _StatusBadge(status: _sale.status),
                      const SizedBox(width: 8),
                      _PaymentBadge(status: _sale.paymentStatus),
                    ],
                  ),

                  const SizedBox(height: 16),
                  _buildInfoCard(tc),

                  const SizedBox(height: 20),
                  Text('SALE ITEMS', style: AppText.label.copyWith(color: tc.ink3)),
                  const SizedBox(height: 8),
                  ..._sale.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ItemCard(item: item, tc: tc),
                    ),
                  ),
                  if (_sale.items.isEmpty)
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

                  const SizedBox(height: 20),
                  Text('PAYMENT SUMMARY',
                      style: AppText.label.copyWith(color: tc.ink3)),
                  const SizedBox(height: 8),
                  _buildPaymentSummary(tc),

                  const SizedBox(height: 20),
                  Text('PAYMENTS', style: AppText.label.copyWith(color: tc.ink3)),
                  const SizedBox(height: 8),
                  if (_sale.payments.isEmpty)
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
                    ..._sale.payments.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PaymentCard(payment: p, tc: tc),
                      ),
                    ),

                  SizedBox(height: 100 + bottom),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomSheet: _buildCta(tc, bottom),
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
            onTap: () => Navigator.pop(context),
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
                  const Text(
                    'Sales History',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _showPrintSheet,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: tc.chipLine),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D101214),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(Icons.print_outlined, size: 18, color: tc.ink2),
            ),
          ),
        ],
      ),
    );
  }

  // ── Info card ────────────────────────────────────────────────────────────────

  Widget _buildInfoCard(ThemeColor tc) {
    final rows = <(String, String?)>[
      ('Reference', _sale.referenceNo),
      ('Date', _sale.saleDate),
      ('Branch', _sale.branchName),
      ('Cashier', _sale.cashierName),
      ('Customer', _sale.customerName ?? 'Walk-in'),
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
            child: Text('SALE INFO', style: AppText.label.copyWith(color: tc.ink3)),
          ),
          ...rows.map(
            (entry) => Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tc.line2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry.$1,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.5,
                      color: tc.ink3,
                    ),
                  ),
                  Text(
                    entry.$2 ?? '—',
                    style: TextStyle(
                      fontFamily: entry.$1 == 'Reference' ? 'monospace' : 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: tc.ink,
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

  // ── Payment summary ─────────────────────────────────────────────────────────

  Widget _buildPaymentSummary(ThemeColor tc) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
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
          _FinRow(label: 'Subtotal', value: _sale.subtotal, tc: tc),
          if (_sale.discountAmount > 0)
            _FinRow(label: 'Discount', value: -_sale.discountAmount, tc: tc),
          _FinRow(label: 'Tax', value: _sale.taxAmount, tc: tc),
          Divider(color: tc.line2, height: 1),
          _FinRow(
            label: 'Grand Total',
            value: _sale.grandTotal,
            tc: tc,
            bold: true,
            valueFontSize: 17,
          ),
          _FinRow(
            label: 'Paid',
            value: _sale.paidAmount,
            tc: tc,
            valueColor: tc.emInk,
          ),
        ],
      ),
    );
  }

  // ── CTA ──────────────────────────────────────────────────────────────────────

  Widget _buildCta(ThemeColor tc, double bottom) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, 14, AppSpacing.gutter, bottom + 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tc.bg.withValues(alpha: 0), tc.bg],
          stops: const [0, 0.32],
        ),
      ),
      child: GestureDetector(
        onTap: _showPrintSheet,
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: tc.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tc.chipLine),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.print_outlined, size: 16, color: tc.ink2),
              const SizedBox(width: 8),
              Text(
                'Print Receipt',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: tc.ink,
                ),
              ),
            ],
          ),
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

// ─── Item card ────────────────────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  final SaleItemEntity item;
  final ThemeColor tc;

  const _ItemCard({required this.item, required this.tc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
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
              Text(
                _fmt(item.lineTotal),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: tc.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatCol('QTY', item.quantity.toString(), tc),
              _StatCol('UNIT', _fmt(item.unitPrice), tc),
              _StatCol('DISCOUNT', _fmt(item.discountAmount), tc),
              _StatCol('TAX', _fmt(item.taxAmount), tc),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String label;
  final String value;
  final ThemeColor tc;

  const _StatCol(this.label, this.value, this.tc);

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
              color: tc.ink,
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
  final SalePaymentEntity payment;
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
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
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
            child: Icon(Icons.credit_card_outlined, size: 18, color: tc.emInk),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              payment.methodLabel ?? payment.method ?? 'Payment',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: tc.ink,
              ),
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
    this.bold = false,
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
              fontSize: bold ? 15 : 13.5,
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
}

// ─── Receipt options sheet ─────────────────────────────────────────────────────

class _ReceiptOptionsSheet extends StatelessWidget {
  final String? referenceNo;
  final VoidCallback onDownload;

  const _ReceiptOptionsSheet({
    required this.referenceNo,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottom + 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: tc.iconSq,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(Icons.print_outlined, color: tc.ink2, size: 18),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Receipt',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: tc.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        referenceNo ?? '—',
                        style: TextStyle(
                          fontFamily: 'monospace',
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
            child: InkWell(
              onTap: onDownload,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 15),
                child: Row(
                  children: [
                    Icon(Icons.download_outlined, size: 19, color: tc.accent),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        'Download Receipt',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: tc.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 9),

          // Dismiss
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

// ─── Status badges ────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final SaleStatus status;

  const _StatusBadge({required this.status});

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

class _PaymentBadge extends StatelessWidget {
  final SalePaymentStatus status;

  const _PaymentBadge({required this.status});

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

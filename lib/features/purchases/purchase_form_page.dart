import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import 'purchase_model.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class PurchaseFormPage extends StatefulWidget {
  final PurchaseOrderEntity? existing;

  const PurchaseFormPage({super.key, this.existing});

  @override
  State<PurchaseFormPage> createState() => _PurchaseFormPageState();
}

class _PurchaseFormPageState extends State<PurchaseFormPage> {
  final _supplierCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _taxCtrl = TextEditingController(text: '0');
  final _shippingCtrl = TextEditingController(text: '0');

  String? _supplierName;
  String _purchaseDate = _today();
  String _expectedDelivery = _today();

  final List<_LineItem> _lines = [];

  bool get _isEdit => widget.existing != null;

  static String _today() {
    final now = DateTime.now();
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _supplierName = e.supplierName;
      _supplierCtrl.text = e.supplierName ?? '';
      _purchaseDate = e.purchaseDate ?? _today();
      _expectedDelivery = e.expectedDelivery ?? _today();
      _notesCtrl.text = e.notes ?? '';
      _discountCtrl.text = e.overallDiscount.toStringAsFixed(0);
      _taxCtrl.text = e.tax.toStringAsFixed(0);
      _shippingCtrl.text = e.shipping.toStringAsFixed(0);
      for (final item in e.items) {
        _lines.add(_LineItem.fromEntity(item));
      }
    }
  }

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _notesCtrl.dispose();
    _discountCtrl.dispose();
    _taxCtrl.dispose();
    _shippingCtrl.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  // ── Computed totals ─────────────────────────────────────────────────────────

  double get _subTotal =>
      _lines.fold(0.0, (s, l) => s + l.lineTotal);

  double get _overallDiscount =>
      double.tryParse(_discountCtrl.text) ?? 0;

  double get _tax => double.tryParse(_taxCtrl.text) ?? 0;

  double get _shipping => double.tryParse(_shippingCtrl.text) ?? 0;

  double get _total => _subTotal - _overallDiscount + _tax + _shipping;

  // ── Actions ─────────────────────────────────────────────────────────────────

  void _addLine() {
    setState(() => _lines.add(_LineItem()));
  }

  void _removeLine(int idx) {
    setState(() {
      _lines[idx].dispose();
      _lines.removeAt(idx);
    });
  }

  void _save(PurchaseStatus status) {
    if (_supplierName == null || _supplierName!.isEmpty) {
      _toast('Please select a supplier');
      return;
    }
    if (_lines.isEmpty) {
      _toast('Please add at least one product');
      return;
    }

    final existing = widget.existing;
    final now = DateTime.now();
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final todayStr =
        '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';

    final order = PurchaseOrderEntity(
      id: existing?.id ?? now.millisecondsSinceEpoch,
      referenceNo: existing?.referenceNo ??
          'PO-${now.year}-${now.millisecondsSinceEpoch.toString().substring(7)}',
      supplierName: _supplierName,
      status: status,
      paymentStatus: PaymentStatus.unpaid,
      total: _total,
      paid: 0,
      overallDiscount: _overallDiscount,
      tax: _tax,
      shipping: _shipping,
      purchaseDate: _purchaseDate,
      expectedDelivery: _expectedDelivery,
      orderedAt: status == PurchaseStatus.ordered ? todayStr : null,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      items: _lines
          .map(
            (l) => PurchaseItemEntity(
              productName: l.nameCtrl.text.trim(),
              sku: l.skuCtrl.text.trim().isEmpty ? null : l.skuCtrl.text.trim(),
              orderedQty: l.qty,
              receivedQty: 0,
              unitCost: l.unitCost,
              discount: l.lineDiscount,
            ),
          )
          .toList(),
    );

    Navigator.pop(context, order);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _pickSupplier() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);

    // Mock supplier list
    const suppliers = [
      'Darryl Osborn',
      'Sheila Medina',
      'Jade Harmon',
      'Cole Reynolds',
      'Libby Bradford',
    ];

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _SupplierPicker(
        tc: tc,
        suppliers: suppliers,
        selected: _supplierName,
      ),
    );

    if (picked != null) {
      setState(() {
        _supplierName = picked;
        _supplierCtrl.text = picked;
      });
    }
  }

  Future<void> _pickDate(bool isExpected) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final formatted =
          '${picked.day.toString().padLeft(2, '0')} ${months[picked.month - 1]} ${picked.year}';
      setState(() {
        if (isExpected) {
          _expectedDelivery = formatted;
        } else {
          _purchaseDate = formatted;
        }
      });
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: tc.bg,
        body: Column(
          children: [
            // ── Sticky header ───────────────────────────────────────────────
            _buildHeader(tc, top),

            // ── Scrollable content ──────────────────────────────────────────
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
                    // Supplier
                    _FieldLabel('Supplier', required: true),
                    const SizedBox(height: 7),
                    _supplierField(tc),

                    const SizedBox(height: 16),

                    // Dates grid
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('Purchase date', required: true),
                              const SizedBox(height: 7),
                              _dateField(tc, _purchaseDate, () => _pickDate(false)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('Expected delivery'),
                              const SizedBox(height: 7),
                              _dateField(tc, _expectedDelivery, () => _pickDate(true)),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Products header
                    Row(
                      children: [
                        Text(
                          'Products',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: tc.ink,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _addLine,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, size: 14, color: tc.accent),
                              const SizedBox(width: 5),
                              Text(
                                'Add product',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: tc.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Product lines
                    if (_lines.isEmpty)
                      Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: tc.surface,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: tc.line),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'No products added yet',
                          style: AppText.meta.copyWith(color: tc.ph),
                        ),
                      )
                    else
                      ...List.generate(
                        _lines.length,
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _ProductLineCard(
                            tc: tc,
                            line: _lines[i],
                            onRemove: () => _removeLine(i),
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ),

                    const SizedBox(height: 22),

                    // Order summary label
                    Text(
                      'ORDER SUMMARY',
                      style: AppText.label.copyWith(color: tc.ink3),
                    ),
                    const SizedBox(height: 8),

                    // Summary card
                    _buildSummaryCard(tc),

                    const SizedBox(height: 16),

                    // Notes
                    _FieldLabel('Notes'),
                    const SizedBox(height: 7),
                    _buildNotesField(tc),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // ── Sticky actions ──────────────────────────────────────────────
            _buildActions(tc, bottom),
          ],
        ),
      ),
    );
  }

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
                  Text(
                    'Purchase Orders',
                    style: TextStyle(
                      fontFamily: 'Inter',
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

  Widget _supplierField(ThemeColor tc) {
    return GestureDetector(
      onTap: _pickSupplier,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tc.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _supplierName != null ? tc.line : tc.accent,
            width: _supplierName != null ? 1 : 1.5,
          ),
          boxShadow: _supplierName == null
              ? [
                  BoxShadow(
                    color: tc.accent.withValues(alpha: 0.10),
                    spreadRadius: 4,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _supplierName ?? '— Select supplier —',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: _supplierName != null ? tc.ink : tc.ph,
                  letterSpacing: -0.1,
                  fontWeight: _supplierName != null
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, size: 18, color: tc.ink3),
          ],
        ),
      ),
    );
  }

  Widget _dateField(ThemeColor tc, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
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
                value,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: tc.ink,
                ),
              ),
            ),
            Icon(Icons.calendar_today_outlined, size: 16, color: tc.ink3),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ThemeColor tc) {
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04101214),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _SummaryRow(
            label: 'Sub total',
            value: _subTotal,
            tc: tc,
            trailing: null,
          ),
          const SizedBox(height: 4),
          _SummaryInputRow(
            label: 'Overall discount',
            controller: _discountCtrl,
            tc: tc,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          _SummaryInputRow(
            label: 'Tax',
            controller: _taxCtrl,
            tc: tc,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          _SummaryInputRow(
            label: 'Shipping',
            controller: _shippingCtrl,
            tc: tc,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 4),
          Divider(color: tc.line, height: 18, thickness: 1.5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: tc.ink,
                ),
              ),
              Text(
                _fmtNum(_total),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: tc.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesField(ThemeColor tc) {
    return Container(
      decoration: BoxDecoration(
        color: tc.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tc.line),
      ),
      child: TextField(
        controller: _notesCtrl,
        minLines: 2,
        maxLines: 4,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 15,
          color: tc.ink,
        ),
        decoration: InputDecoration(
          hintText: 'Internal notes about this order',
          hintStyle: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            color: tc.ph,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(14),
        ),
      ),
    );
  }

  Widget _buildActions(ThemeColor tc, double bottom) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        14,
        AppSpacing.gutter,
        bottom + 16,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tc.bg.withValues(alpha: 0),
            tc.bg,
            tc.bg,
          ],
          stops: const [0, 0.28, 1],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Save & Mark as Ordered
          GestureDetector(
            onTap: () => _save(PurchaseStatus.ordered),
            child: Container(
              height: 52,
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
                  const Icon(Icons.arrow_upward_rounded,
                      color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  const Text(
                    'Save & Mark as Ordered',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Save as Draft
          GestureDetector(
            onTap: () => _save(PurchaseStatus.draft),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tc.chipLine),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.crop_square_rounded,
                      color: tc.ink2, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Save as Draft',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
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

  String _fmtNum(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }
}

// ─── Line item model ──────────────────────────────────────────────────────────

class _LineItem {
  final TextEditingController nameCtrl;
  final TextEditingController skuCtrl;
  final TextEditingController qtyCtrl;
  final TextEditingController costCtrl;
  final TextEditingController discCtrl;

  _LineItem()
      : nameCtrl = TextEditingController(),
        skuCtrl = TextEditingController(),
        qtyCtrl = TextEditingController(text: '1'),
        costCtrl = TextEditingController(text: '0'),
        discCtrl = TextEditingController(text: '0');

  factory _LineItem.fromEntity(PurchaseItemEntity e) {
    final l = _LineItem();
    l.nameCtrl.text = e.productName ?? '';
    l.skuCtrl.text = e.sku ?? '';
    l.qtyCtrl.text = e.orderedQty.toString();
    l.costCtrl.text = e.unitCost.toStringAsFixed(2);
    l.discCtrl.text = e.discount.toStringAsFixed(0);
    return l;
  }

  int get qty => int.tryParse(qtyCtrl.text) ?? 0;
  double get unitCost => double.tryParse(costCtrl.text) ?? 0;
  double get lineDiscount => double.tryParse(discCtrl.text) ?? 0;
  double get lineTotal => (unitCost * qty) - lineDiscount;

  void dispose() {
    nameCtrl.dispose();
    skuCtrl.dispose();
    qtyCtrl.dispose();
    costCtrl.dispose();
    discCtrl.dispose();
  }
}

// ─── Product line card ────────────────────────────────────────────────────────

class _ProductLineCard extends StatelessWidget {
  final ThemeColor tc;
  final _LineItem line;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _ProductLineCard({
    required this.tc,
    required this.line,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 14),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04101214),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + delete
          Row(
            children: [
              Expanded(
                child: _InlineField(
                  controller: line.nameCtrl,
                  hint: 'Product name',
                  tc: tc,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: tc.ink,
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onRemove,
                child: Icon(Icons.delete_outline_rounded,
                    size: 18, color: tc.redInk),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // SKU
          _InlineField(
            controller: line.skuCtrl,
            hint: 'SKU (optional)',
            tc: tc,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11.5,
              color: tc.ink3,
            ),
            onChanged: (_) => onChanged(),
          ),

          const SizedBox(height: 11),

          // QTY / UNIT COST / DISCOUNT
          Row(
            children: [
              Expanded(
                child: _NumCell(
                  label: 'QTY',
                  controller: line.qtyCtrl,
                  tc: tc,
                  onChanged: (_) => onChanged(),
                  isDecimal: false,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumCell(
                  label: 'UNIT COST',
                  controller: line.costCtrl,
                  tc: tc,
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _NumCell(
                  label: 'DISCOUNT',
                  controller: line.discCtrl,
                  tc: tc,
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          // Line total
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total: ${_fmt(line.lineTotal)}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: tc.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }
}

class _InlineField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ThemeColor tc;
  final TextStyle style;
  final ValueChanged<String> onChanged;

  const _InlineField({
    required this.controller,
    required this.hint,
    required this.tc,
    required this.style,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: style,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: tc.ph),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}

class _NumCell extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ThemeColor tc;
  final ValueChanged<String> onChanged;
  final bool isDecimal;

  const _NumCell({
    required this.label,
    required this.controller,
    required this.tc,
    required this.onChanged,
    this.isDecimal = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: tc.ink3,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: tc.fieldBg,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: tc.line),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            keyboardType:
                TextInputType.numberWithOptions(decimal: isDecimal),
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                isDecimal ? RegExp(r'[\d.]') : RegExp(r'\d'),
              ),
            ],
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Summary row ──────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final ThemeColor tc;
  final Widget? trailing;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.tc,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: tc.ink3,
            ),
          ),
          const Spacer(),
          Text(
            _fmt(value),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }
}

class _SummaryInputRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ThemeColor tc;
  final ValueChanged<String> onChanged;

  const _SummaryInputRow({
    required this.label,
    required this.controller,
    required this.tc,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13.5,
              color: tc.ink3,
            ),
          ),
          const Spacer(),
          Container(
            width: 100,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: tc.fieldBg,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: tc.line),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: tc.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Field label ──────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool required;

  const _FieldLabel(this.text, {this.required = false});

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
            ? [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: tc.redInk),
                ),
              ]
            : null,
      ),
    );
  }
}

// ─── Supplier picker sheet ────────────────────────────────────────────────────

class _SupplierPicker extends StatelessWidget {
  final ThemeColor tc;
  final List<String> suppliers;
  final String? selected;

  const _SupplierPicker({
    required this.tc,
    required this.suppliers,
    this.selected,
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
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter, 8, AppSpacing.gutter, 14),
            child: Row(
              children: [
                Text(
                  'Select Supplier',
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
                      color: tc.iconSq,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 16, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              border: Border(top: BorderSide(color: tc.line)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(suppliers.length, (i) {
                final name = suppliers[i];
                final isSelected = name == selected;
                return InkWell(
                  onTap: () => Navigator.pop(context, name),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: i < suppliers.length - 1
                          ? Border(
                              bottom: BorderSide(color: tc.line2),
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: tc.ink,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_rounded,
                              size: 18, color: tc.accent),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

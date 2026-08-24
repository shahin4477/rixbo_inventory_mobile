import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../product/product_model.dart';
import '../supplier/supplier_model.dart';
import 'purchase_model.dart';
import 'purchase_provider.dart';

// ─── Sheet ────────────────────────────────────────────────────────────────────

class CreatePurchaseSheet extends StatefulWidget {
  final PurchaseOrderEntity? existing;

  const CreatePurchaseSheet({super.key, this.existing});

  @override
  State<CreatePurchaseSheet> createState() => _CreatePurchaseSheetState();
}

class _CreatePurchaseSheetState extends State<CreatePurchaseSheet> {
  final _notesCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _taxCtrl = TextEditingController(text: '0');
  final _shippingCtrl = TextEditingController(text: '0');

  SupplierEntity? _selectedSupplier;
  String _purchaseDate = _todayDisplay();
  String _expectedDelivery = _todayDisplay();
  final List<_LineItem> _lines = [];
  bool _isSaving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      if (e.supplierId != null) {
        try {
          _selectedSupplier = Hive.box<SupplierEntity>('supplier')
              .values
              .firstWhere((s) => s.id == e.supplierId);
        } catch (_) {}
      }
      _purchaseDate = e.purchaseDate ?? _purchaseDate;
      _expectedDelivery = e.expectedDelivery ?? _expectedDelivery;
      _notesCtrl.text = e.notes ?? '';
      _discountCtrl.text = e.overallDiscount.toStringAsFixed(0);
      _taxCtrl.text = e.tax.toStringAsFixed(0);
      _shippingCtrl.text = e.shipping.toStringAsFixed(0);
      _lines.addAll(e.items.map((i) => _LineItem.fromEntity(i)));
    }
  }

  List<SupplierEntity> get _activeSuppliers =>
      Hive.box<SupplierEntity>('supplier')
          .values
          .where((s) => s.status == 'active' && s.syncStatus != 'deleted')
          .toList()
        ..sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));

  List<ProductEntity> get _activeProducts =>
      Hive.box<ProductEntity>('products')
          .values
          .where((p) => p.status == 'active' && p.syncStatus != 'deleted')
          .toList()
        ..sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));

  static String _todayDisplay() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${now.day.toString().padLeft(2, '0')} ${months[now.month - 1]} ${now.year}';
  }

  @override
  void dispose() {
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

  double get _subTotal => _lines.fold(0.0, (s, l) => s + l.lineTotal);
  double get _overallDiscount => double.tryParse(_discountCtrl.text) ?? 0;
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

  Future<void> _save(String action) async {
    if (_isSaving) return;
    if (_selectedSupplier == null) {
      _toast('Please select a supplier');
      return;
    }
    if (_selectedSupplier!.id == null) {
      _toast('Selected supplier is not synced yet. Please wait.');
      return;
    }
    if (_lines.isEmpty) {
      _toast('Please add at least one product');
      return;
    }
    if (_lines.any((l) => l.productId == null)) {
      _toast('Please select a product for each line');
      return;
    }

    _isSaving = true;

    final existing = widget.existing;
    final order = PurchaseOrderEntity(
      id: existing?.id,
      referenceNo: existing?.referenceNo,
      supplierId: _selectedSupplier!.id,
      supplierName: _selectedSupplier!.name,
      companyName: _selectedSupplier!.companyName,
      purchaseDate: _purchaseDate,
      expectedDelivery: _expectedDelivery,
      overallDiscount: _overallDiscount,
      tax: _tax,
      shipping: _shipping,
      total: _total,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      items: _lines
          .map(
            (l) => PurchaseItemEntity(
              productId: l.productId,
              productName: l.productName,
              sku: l.sku,
              orderedQty: l.qty,
              unitCost: l.unitCost,
              discount: l.lineDiscount,
            ),
          )
          .toList(),
    );

    if (!mounted) return;
    final provider = context.read<PurchaseProvider>();
    Navigator.pop(context);
    if (_isEdit) {
      await provider.updatePurchase(order, action);
    } else {
      await provider.createPurchase(order, action);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _pickSupplier() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    final picked = await showModalBottomSheet<SupplierEntity>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _SupplierPickerSheet(
        suppliers: _activeSuppliers,
        selected: _selectedSupplier,
        tc: tc,
      ),
    );
    if (picked != null) {
      setState(() => _selectedSupplier = picked);
    }
  }

  Future<void> _pickProduct(int lineIdx) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    final picked = await showModalBottomSheet<ProductEntity>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ProductPickerSheet(
        products: _activeProducts,
        selectedId: _lines[lineIdx].productId,
        tc: tc,
      ),
    );
    if (picked != null) {
      setState(() {
        _lines[lineIdx].productId = picked.id;
        _lines[lineIdx].productName = picked.name ?? '';
        _lines[lineIdx].sku = picked.sku ?? '';
        final costPrice = picked.costPrice ?? 0;
        _lines[lineIdx].costCtrl.text = costPrice.toStringAsFixed(2);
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
    if (picked != null && mounted) {
      const months = [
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
    final bottom = MediaQuery.of(context).padding.bottom;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Container(
        decoration: BoxDecoration(
          color: tc.bg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.93,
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
                  AppSpacing.gutter, 12, AppSpacing.gutter, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? 'Edit Purchase Order' : 'New Purchase Order',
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
                        color: tc.iconSq,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, size: 16, color: tc.ink2),
                    ),
                  ),
                ],
              ),
            ),

            Divider(color: tc.line, height: 1),

            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  16,
                  AppSpacing.gutter,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Supplier
                    _FieldLabel('Supplier', required: true, tc: tc),
                    const SizedBox(height: 7),
                    _PickerField(
                      value: _selectedSupplier != null
                          ? '${_selectedSupplier!.name ?? ''}'
                              '${_selectedSupplier!.companyName != null ? ' · ${_selectedSupplier!.companyName}' : ''}'
                          : null,
                      hint: '— Select supplier —',
                      tc: tc,
                      onTap: _pickSupplier,
                    ),

                    const SizedBox(height: 14),

                    // Date row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('Purchase date', required: true, tc: tc),
                              const SizedBox(height: 7),
                              _DateField(
                                value: _purchaseDate,
                                tc: tc,
                                onTap: () => _pickDate(false),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('Expected delivery', tc: tc),
                              const SizedBox(height: 7),
                              _DateField(
                                value: _expectedDelivery,
                                tc: tc,
                                onTap: () => _pickDate(true),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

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

                    const SizedBox(height: 10),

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
                            onSelectProduct: () => _pickProduct(i),
                            onRemove: () => _removeLine(i),
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Order summary
                    Text('ORDER SUMMARY',
                        style: AppText.label.copyWith(color: tc.ink3)),
                    const SizedBox(height: 8),
                    _SummaryCard(
                      subTotal: _subTotal,
                      total: _total,
                      discountCtrl: _discountCtrl,
                      taxCtrl: _taxCtrl,
                      shippingCtrl: _shippingCtrl,
                      tc: tc,
                      onChanged: () => setState(() {}),
                    ),

                    const SizedBox(height: 14),

                    // Notes
                    _FieldLabel('Notes', tc: tc),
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
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Sticky CTA buttons
            Consumer<PurchaseProvider>(
              builder: (_, prov, _) => Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  12,
                  AppSpacing.gutter,
                  keyboard > 0 ? keyboard + 8 : bottom + 16,
                ),
                decoration: BoxDecoration(
                  color: tc.bg,
                  border: Border(top: BorderSide(color: tc.line)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Save & Order
                    GestureDetector(
                      onTap: prov.isSubmitting ? null : () => _save('ordered'),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: prov.isSubmitting
                              ? tc.disabledBg
                              : tc.accent,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: prov.isSubmitting
                              ? null
                              : const [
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
                            if (prov.isSubmitting)
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: tc.disabledInk,
                                ),
                              )
                            else
                              const Icon(Icons.arrow_upward_rounded,
                                  color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'Save & Mark as Ordered',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600,
                                color: prov.isSubmitting
                                    ? tc.disabledInk
                                    : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Save as Draft
                    GestureDetector(
                      onTap: prov.isSubmitting ? null : () => _save('draft'),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Line Item Model ──────────────────────────────────────────────────────────

class _LineItem {
  int? productId;
  String productName;
  String sku;
  final TextEditingController qtyCtrl;
  final TextEditingController costCtrl;
  final TextEditingController discCtrl;

  _LineItem()
      : productId = null,
        productName = '',
        sku = '',
        qtyCtrl = TextEditingController(text: '1'),
        costCtrl = TextEditingController(text: '0'),
        discCtrl = TextEditingController(text: '0');

  factory _LineItem.fromEntity(PurchaseItemEntity e) {
    final l = _LineItem();
    l.productId = e.productId;
    l.productName = e.productName ?? '';
    l.sku = e.sku ?? '';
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
    qtyCtrl.dispose();
    costCtrl.dispose();
    discCtrl.dispose();
  }
}

// ─── Product Line Card ────────────────────────────────────────────────────────

class _ProductLineCard extends StatelessWidget {
  final ThemeColor tc;
  final _LineItem line;
  final VoidCallback onSelectProduct;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _ProductLineCard({
    required this.tc,
    required this.line,
    required this.onSelectProduct,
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
          // Product selector + delete
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onSelectProduct,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: tc.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            line.productId != null ? tc.line : tc.accent,
                        width: line.productId != null ? 1 : 1.5,
                      ),
                      boxShadow: line.productId == null
                          ? [
                              BoxShadow(
                                color: tc.accent.withValues(alpha: 0.10),
                                spreadRadius: 3,
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                line.productId != null
                                    ? line.productName
                                    : '— Select product —',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.1,
                                  color: line.productId != null
                                      ? tc.ink
                                      : tc.ph,
                                ),
                              ),
                              if (line.productId != null &&
                                  line.sku.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  line.sku,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11.5,
                                    color: tc.ink3,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down,
                            size: 16, color: tc.ink3),
                      ],
                    ),
                  ),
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

// ─── Summary Card ─────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final double subTotal;
  final double total;
  final TextEditingController discountCtrl;
  final TextEditingController taxCtrl;
  final TextEditingController shippingCtrl;
  final ThemeColor tc;
  final VoidCallback onChanged;

  const _SummaryCard({
    required this.subTotal,
    required this.total,
    required this.discountCtrl,
    required this.taxCtrl,
    required this.shippingCtrl,
    required this.tc,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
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
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          _SummaryStaticRow(label: 'Sub total', value: subTotal, tc: tc),
          const SizedBox(height: 4),
          _SummaryInputRow(
              label: 'Overall discount',
              controller: discountCtrl,
              tc: tc,
              onChanged: onChanged),
          const SizedBox(height: 4),
          _SummaryInputRow(
              label: 'Tax',
              controller: taxCtrl,
              tc: tc,
              onChanged: onChanged),
          const SizedBox(height: 4),
          _SummaryInputRow(
              label: 'Shipping',
              controller: shippingCtrl,
              tc: tc,
              onChanged: onChanged),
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
                _fmt(total),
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

class _SummaryStaticRow extends StatelessWidget {
  final String label;
  final double value;
  final ThemeColor tc;

  const _SummaryStaticRow({
    required this.label,
    required this.value,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontFamily: 'Inter', fontSize: 13.5, color: tc.ink3)),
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

  String _fmt(double v) => v.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
}

class _SummaryInputRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ThemeColor tc;
  final VoidCallback onChanged;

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
          Text(label,
              style: TextStyle(
                  fontFamily: 'Inter', fontSize: 13.5, color: tc.ink3)),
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
              onChanged: (_) => onChanged(),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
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

// ─── Shared small widgets ─────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  final bool required;
  final ThemeColor tc;

  const _FieldLabel(this.text, {this.required = false, required this.tc});

  @override
  Widget build(BuildContext context) {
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

class _PickerField extends StatelessWidget {
  final String? value;
  final String hint;
  final ThemeColor tc;
  final VoidCallback onTap;

  const _PickerField({
    required this.value,
    required this.hint,
    required this.tc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tc.fieldBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue ? tc.line : tc.accent,
            width: hasValue ? 1 : 1.5,
          ),
          boxShadow: !hasValue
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
                value ?? hint,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: hasValue ? tc.ink : tc.ph,
                  letterSpacing: -0.1,
                  fontWeight:
                      hasValue ? FontWeight.w600 : FontWeight.w400,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.keyboard_arrow_down, size: 18, color: tc.ink3),
          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String value;
  final ThemeColor tc;
  final VoidCallback onTap;

  const _DateField({
    required this.value,
    required this.tc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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

// ─── Supplier Picker Sheet ────────────────────────────────────────────────────

class _SupplierPickerSheet extends StatefulWidget {
  final List<SupplierEntity> suppliers;
  final SupplierEntity? selected;
  final ThemeColor tc;

  const _SupplierPickerSheet({
    required this.suppliers,
    required this.selected,
    required this.tc,
  });

  @override
  State<_SupplierPickerSheet> createState() => _SupplierPickerSheetState();
}

class _SupplierPickerSheetState extends State<_SupplierPickerSheet> {
  final _searchCtrl = TextEditingController();
  List<SupplierEntity> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.suppliers;
    _searchCtrl.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.suppliers
          : widget.suppliers.where((s) {
              return (s.name?.toLowerCase().contains(q) ?? false) ||
                  (s.companyName?.toLowerCase().contains(q) ?? false);
            }).toList();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = widget.tc;
    final bottom = MediaQuery.of(context).padding.bottom;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.80,
      ),
      padding: EdgeInsets.only(bottom: keyboard),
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
                AppSpacing.gutter, 12, AppSpacing.gutter, 12),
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
                        color: tc.iconSq, shape: BoxShape.circle),
                    child: Icon(Icons.close, size: 16, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, 10),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: tc.fieldBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: tc.line),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search_rounded, size: 16, color: tc.ph),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: tc.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search suppliers…',
                        hintStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: tc.ph,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),

          Divider(color: tc.line, height: 1),

          // List
          Flexible(
            child: _filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No active suppliers found',
                      style: AppText.meta.copyWith(color: tc.ph),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final s = _filtered[i];
                      final isSelected =
                          widget.selected?.id == s.id;
                      return InkWell(
                        onTap: () => Navigator.pop(context, s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutter,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: tc.line2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.name ?? '—',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: tc.ink,
                                      ),
                                    ),
                                    if (s.companyName != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        s.companyName!,
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12.5,
                                          color: tc.ink3,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_rounded,
                                    size: 18, color: tc.accent),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          SizedBox(height: bottom + 8),
        ],
      ),
    );
  }
}

// ─── Product Picker Sheet ─────────────────────────────────────────────────────

class _ProductPickerSheet extends StatefulWidget {
  final List<ProductEntity> products;
  final int? selectedId;
  final ThemeColor tc;

  const _ProductPickerSheet({
    required this.products,
    required this.selectedId,
    required this.tc,
  });

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final _searchCtrl = TextEditingController();
  List<ProductEntity> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.products;
    _searchCtrl.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.products
          : widget.products.where((p) {
              return (p.name?.toLowerCase().contains(q) ?? false) ||
                  (p.sku?.toLowerCase().contains(q) ?? false);
            }).toList();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = widget.tc;
    final bottom = MediaQuery.of(context).padding.bottom;
    final keyboard = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.80,
      ),
      padding: EdgeInsets.only(bottom: keyboard),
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
                AppSpacing.gutter, 12, AppSpacing.gutter, 12),
            child: Row(
              children: [
                Text(
                  'Select Product',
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
                    child: Icon(Icons.close, size: 16, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, 10),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: tc.fieldBg,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: tc.line),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search_rounded, size: 16, color: tc.ph),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: tc.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by name or SKU…',
                        hintStyle: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: tc.ph,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),

          Divider(color: tc.line, height: 1),

          // List
          Flexible(
            child: _filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No active products found',
                      style: AppText.meta.copyWith(color: tc.ph),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final p = _filtered[i];
                      final isSelected = widget.selectedId == p.id;
                      return InkWell(
                        onTap: () => Navigator.pop(context, p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.gutter,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: tc.line2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name ?? '—',
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: tc.ink,
                                      ),
                                    ),
                                    if (p.sku != null &&
                                        p.sku!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Text(
                                            p.sku!,
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 12,
                                              color: tc.ink3,
                                            ),
                                          ),
                                          if (p.costPrice != null) ...[
                                            Text(
                                              '  ·  Cost: ${p.costPrice!.toStringAsFixed(2)}',
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12,
                                                color: tc.ink3,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_rounded,
                                    size: 18, color: tc.accent),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          SizedBox(height: bottom + 8),
        ],
      ),
    );
  }
}

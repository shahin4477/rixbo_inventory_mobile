import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../l10n/app_localizations.dart';
import '../product/product_model.dart';
import 'damage_wastage_provider.dart';

// ─── Local form item ─────────────────────────────────────────────────────────

class _DwItem {
  final int productId;
  final String productName;
  final String? sku;
  final int? currentStock;
  final TextEditingController qtyCtrl;
  final TextEditingController costCtrl;

  _DwItem({
    required this.productId,
    required this.productName,
    this.sku,
    this.currentStock,
    String qty = '1',
    String cost = '',
  })  : qtyCtrl = TextEditingController(text: qty),
        costCtrl = TextEditingController(text: cost);

  double get total {
    final qty = int.tryParse(qtyCtrl.text) ?? 0;
    final cost = double.tryParse(costCtrl.text) ?? 0;
    return qty * cost;
  }

  void dispose() {
    qtyCtrl.dispose();
    costCtrl.dispose();
  }

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'quantity': int.tryParse(qtyCtrl.text) ?? 0,
        'unit_cost': double.tryParse(costCtrl.text) ?? 0,
      };
}

// ─── Reason options ───────────────────────────────────────────────────────────

const _kReasons = [
  ('expired', 'Expired'),
  ('broken', 'Broken'),
  ('theft', 'Theft'),
  ('transit_damage', 'Transit Damage'),
  ('quality_reject', 'Quality Reject'),
  ('other', 'Other'),
];

// ─── Page ────────────────────────────────────────────────────────────────────

class DamageWastageFormPage extends StatefulWidget {
  const DamageWastageFormPage({super.key});

  @override
  State<DamageWastageFormPage> createState() => _DamageWastageFormPageState();
}

class _DamageWastageFormPageState extends State<DamageWastageFormPage> {
  DateTime _damageDate = DateTime.now();
  String? _reason;
  final List<_DwItem> _items = [];
  final _notesCtrl = TextEditingController();

  final _fmt = NumberFormat('#,##0.00');

  @override
  void dispose() {
    _notesCtrl.dispose();
    for (final item in _items) { item.dispose(); }
    super.dispose();
  }

  double get _totalLoss => _items.fold(0, (sum, i) => sum + i.total);

  String get _dateLabel {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${_damageDate.day} ${m[_damageDate.month - 1]} ${_damageDate.year}';
  }

  String get _dateApi =>
      '${_damageDate.year}-${_damageDate.month.toString().padLeft(2,'0')}-${_damageDate.day.toString().padLeft(2,'0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _damageDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _damageDate = picked);
  }

  void _pickReason() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ReasonSheet(
        tc: tc,
        selected: _reason,
        onSelect: (v) {
          setState(() => _reason = v);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _pickProduct() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ProductPickerSheet(
        tc: tc,
        onSelect: (p) {
          setState(() {
            _items.add(_DwItem(
              productId: p.id!,
              productName: p.name ?? '—',
              sku: p.sku,
              currentStock: p.currentStock,
              cost: p.costPrice != null ? p.costPrice!.toStringAsFixed(2) : '',
            ));
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _removeItem(int index) {
    _items[index].dispose();
    setState(() => _items.removeAt(index));
  }

  bool _validate() {
    if (_reason == null) {
      _showError('Please select a reason');
      return false;
    }
    if (_items.isEmpty) {
      _showError('Add at least one damaged product');
      return false;
    }
    for (final item in _items) {
      if ((int.tryParse(item.qtyCtrl.text) ?? 0) <= 0) {
        _showError('Quantity must be greater than 0');
        return false;
      }
      if ((double.tryParse(item.costCtrl.text) ?? 0) <= 0) {
        _showError('Unit cost must be greater than 0');
        return false;
      }
    }
    return true;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: ThemeColor.instance.redInk),
    );
  }

  Future<void> _submit(String action) async {
    if (!_validate()) return;
    final payload = {
      'damage_date': _dateApi,
      'reason_code': _reason,
      'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      'action': action,
      'items': _items.map((i) => i.toJson()).toList(),
    };
    final provider = context.read<DamageWastageProvider>();
    final ok = await provider.createRecord(payload);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Scaffold(
      backgroundColor: tc.bg,
      body: Column(
        children: [
          _buildHeader(tc),
          Expanded(child: _buildBody(tc)),
          _buildStickyCtas(tc),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeColor tc) {
    final t = AppLocalizations.of(context)!;

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          color: tc.blurHeaderBg,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: tc.surface,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: tc.chipLine),
                        boxShadow: const [BoxShadow(color: Color(0x0D101214), blurRadius: 2, offset: Offset(0, 1))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.chevron_left, size: 18, color: tc.ink),
                          const SizedBox(width: 2),
                          Text(t.damageAndWastage,
                            style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                                fontWeight: FontWeight.w600, color: tc.ink)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ThemeColor tc) {
    
    final t = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      
      padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 18, AppSpacing.gutter, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [        

          // Date + Reason row
          Row(
            children: [
              Expanded(child: _buildDateField(tc)),
              const SizedBox(width: 12),
              Expanded(child: _buildReasonField(tc)),
            ],
          ),

          const SizedBox(height: 8),        

          // Damaged Products header
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 22, 2, 0),
            child: Row(
              children: [
                Text(
                  t.damagedProducts,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                      fontWeight: FontWeight.w700, letterSpacing: -0.2, color: tc.ink)),
                const Spacer(),
                GestureDetector(
                  onTap: _pickProduct,
                  child: Row(
                    children: [
                      Icon(Icons.add, size: 13, color: tc.accent),
                      const SizedBox(width: 5),
                      Text(t.addProduct,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                            fontWeight: FontWeight.w600, color: tc.accent)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Product line items
          const SizedBox(height: 12),
          ...List.generate(_items.length, (i) => Padding(
            padding: EdgeInsets.only(bottom: i < _items.length - 1 ? 10 : 0),
            child: _ProductLineCard(
              tc: tc,
              item: _items[i],
              onRemove: () => _removeItem(i),
              onChanged: () => setState(() {}),
            ),
          )),

          if (_items.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                border: Border.all(color: tc.line, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(AppRadius.tile),
              ),
              child: Column(
                children: [
                  Icon(Icons.add_box_outlined, size: 32, color: tc.ink3),
                  const SizedBox(height: 8),
                  Text('Tap "Add product" to add damaged items',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: tc.ink3)),
                ],
              ),
            ),

          // Summary
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 4, bottom: 8),
            child: Text(t.summary,
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                  fontWeight: FontWeight.w600, letterSpacing: 0.4,
                  color: tc.ink3)),
          ),
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: tc.line),
              boxShadow: const [BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1))],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: [
                Text(t.totalLossAmount,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 14.5,
                      fontWeight: FontWeight.w700, color: tc.ink)),
                const Spacer(),
                Text(_fmt.format(_totalLoss),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: tc.redInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),

          // Notes
          const SizedBox(height: 16),
          Text(t.notes,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                fontWeight: FontWeight.w600, color: tc.ink)),
          const SizedBox(height: 7),
          Container(
            decoration: BoxDecoration(
              color: tc.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tc.line),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: TextField(
              controller: _notesCtrl,
              maxLines: 3,
              style: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ink),
              decoration: InputDecoration(
                hintText: t.writeHere,
                hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ph),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(ThemeColor tc) {
    final t = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(text: TextSpan(children: [
          TextSpan(text: t.damageDate,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600, color: tc.ink)),
          TextSpan(text: '*', style: TextStyle(color: tc.redInk, fontSize: 13)),
        ])),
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
                  child: Text(_dateLabel,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14.5,
                        fontWeight: FontWeight.w600, color: tc.ink)),
                ),
                Icon(Icons.calendar_today_outlined, size: 16, color: tc.ink3),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonField(ThemeColor tc) {
    final t = AppLocalizations.of(context)!;

    final hasReason = _reason != null;
    final label = hasReason
        ? _kReasons.firstWhere((r) => r.$1 == _reason, orElse: () => (_reason!, _reason!)).$2
        : t.select;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(text: TextSpan(children: [
          TextSpan(text: t.reason,
            style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600, color: tc.ink)),
          TextSpan(text: '*', style: TextStyle(color: tc.redInk, fontSize: 13)),
        ])),
        const SizedBox(height: 7),
        GestureDetector(
          onTap: _pickReason,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: tc.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasReason ? tc.accent : tc.line,
                width: hasReason ? 1.5 : 1,
              ),
              boxShadow: hasReason
                  ? [BoxShadow(color: tc.accent.withValues(alpha: 0.10), spreadRadius: 4)]
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(label,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: hasReason ? tc.ink : tc.ph)),
                ),
                Icon(Icons.keyboard_arrow_down, size: 18, color: tc.ink3),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStickyCtas(ThemeColor tc) {

    return Consumer<DamageWastageProvider>(
      builder: (_, provider, __) {
        final loading = provider.isActioning;
    final t = AppLocalizations.of(context)!;

        return Container(
          
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tc.bg.withValues(alpha: 0), tc.bg, tc.bg],
              stops: const [0, 0.45, 1],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 14, AppSpacing.gutter, 30),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: loading ? null : () => _submit('draft'),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: tc.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: tc.chipLine),
                    ),
                    alignment: Alignment.center,
                    child: Text(t.saveDraft,
                      style: TextStyle(fontFamily: 'Inter', fontSize: 14.5,
                          fontWeight: FontWeight.w600, color: tc.ink)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: loading ? null : () => _submit('submit'),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: loading ? tc.disabledBg : tc.accent,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: loading ? null : const [
                        BoxShadow(color: Color(0x28101214), blurRadius: 20, offset: Offset(0, 8)),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: loading
                        ? const SizedBox(width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(t.submitForApproval,
                            style: TextStyle(fontFamily: 'Inter', fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: loading ? tc.disabledInk : Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Product line card ────────────────────────────────────────────────────────

class _ProductLineCard extends StatelessWidget {
  final ThemeColor tc;
  final _DwItem item;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const _ProductLineCard({
    required this.tc,
    required this.item,
    required this.onRemove,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0.00');
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: tc.line),
        boxShadow: const [BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.productName,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 14.5,
                      fontWeight: FontWeight.w600, letterSpacing: -0.1, color: tc.ink)),
              ),
              GestureDetector(
                onTap: onRemove,
                child: Icon(Icons.delete_outline, size: 16, color: tc.redInk),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            [if (item.sku != null) item.sku!, if (item.currentStock != null) 'Stock: ${item.currentStock}'].join(' · '),
            style: TextStyle(fontFamily: 'monospace', fontSize: 11.5, color: tc.ink3),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(child: _miniField(tc, context, 'QTY', item.qtyCtrl,
                  isInt: true, onChanged: onChanged)),
              const SizedBox(width: 8),
              Expanded(child: _miniField(tc, context, 'UNIT COST', item.costCtrl,
                  isInt: false, onChanged: onChanged)),
            ],
          ),
          const SizedBox(height: 9),
          Align(
            alignment: Alignment.centerRight,
            child: Text('Total: ${fmt.format(item.total)}',
              style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                  fontWeight: FontWeight.w700, color: tc.redInk,
                  fontFeatures: const [FontFeature.tabularFigures()])),
          ),
        ],
      ),
    );
  }

  Widget _miniField(ThemeColor tc, BuildContext context, String label,
      TextEditingController ctrl, {required bool isInt, required VoidCallback onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
          style: TextStyle(fontFamily: 'Inter', fontSize: 10,
              fontWeight: FontWeight.w600, letterSpacing: 0.3, color: tc.ink3)),
        const SizedBox(height: 5),
        Container(
          height: 38,
          decoration: BoxDecoration(
            color: tc.fieldBg,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: tc.line),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.centerLeft,
          child: TextField(
            controller: ctrl,
            onChanged: (_) => onChanged(),
            keyboardType: TextInputType.numberWithOptions(decimal: !isInt),
            inputFormatters: isInt
                ? [FilteringTextInputFormatter.digitsOnly]
                : [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
            style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                fontWeight: FontWeight.w600, color: tc.ink),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Reason picker sheet ──────────────────────────────────────────────────────

class _ReasonSheet extends StatelessWidget {
  final ThemeColor tc;
  final String? selected;
  final void Function(String) onSelect;

  const _ReasonSheet({required this.tc, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38, height: 5,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: tc.ink3.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tc.line),
              ),
              child: Column(
                children: List.generate(_kReasons.length, (i) {
                  final r = _kReasons[i];
                  final isSelected = selected == r.$1;
                  return GestureDetector(
                    onTap: () => onSelect(r.$1),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        border: i < _kReasons.length - 1
                            ? Border(bottom: BorderSide(color: tc.line2))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(r.$2,
                              style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? tc.accent : tc.ink)),
                          ),
                          if (isSelected)
                            Icon(Icons.check, size: 18, color: tc.accent),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 9),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity, height: 54,
                decoration: BoxDecoration(
                  color: tc.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: tc.line),
                ),
                alignment: Alignment.center,
                child: Text('Cancel',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                      fontWeight: FontWeight.w700, color: tc.ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Product picker sheet ─────────────────────────────────────────────────────

class _ProductPickerSheet extends StatefulWidget {
  final ThemeColor tc;
  final void Function(ProductEntity) onSelect;

  const _ProductPickerSheet({required this.tc, required this.onSelect});

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final _ctrl = TextEditingController();
  List<ProductEntity> _results = [];

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _search(String q) {
    final all = Hive.box<ProductEntity>('products').values
        .where((p) => p.status == 'active' && p.syncStatus != 'deleted')
        .toList();
    if (q.trim().isEmpty) {
      setState(() => _results = all.take(30).toList());
      return;
    }
    final lq = q.toLowerCase();
    setState(() => _results = all.where((p) =>
      (p.name ?? '').toLowerCase().contains(lq) ||
      (p.sku ?? '').toLowerCase().contains(lq)
    ).take(30).toList());
  }

  @override
  Widget build(BuildContext context) {
    final tc = widget.tc;
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: tc.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              width: 38, height: 5,
              margin: const EdgeInsets.only(top: 12, bottom: 14),
              decoration: BoxDecoration(
                color: tc.ink3.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Select Product',
                style: TextStyle(fontFamily: 'Inter', fontSize: 17,
                    fontWeight: FontWeight.w700, color: tc.ink)),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: tc.fieldBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: tc.line),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                child: Row(
                  children: [
                    Icon(Icons.search, size: 18, color: tc.ph),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        autofocus: true,
                        onChanged: _search,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ink),
                        decoration: InputDecoration(
                          hintText: 'Search products…',
                          hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ph),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text('No products found',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: tc.ink3)))
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      itemCount: _results.length,
                      separatorBuilder: (_, __) => Divider(color: tc.line2, height: 1),
                      itemBuilder: (_, i) {
                        final p = _results[i];
                        return GestureDetector(
                          onTap: () => widget.onSelect(p),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(p.name ?? '—',
                                        style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                                            fontWeight: FontWeight.w600, color: tc.ink)),
                                      if (p.sku != null || p.currentStock != null)
                                        Text(
                                          [if (p.sku != null) p.sku!, if (p.currentStock != null) 'Stock: ${p.currentStock}'].join(' · '),
                                          style: TextStyle(fontFamily: 'monospace',
                                              fontSize: 12, color: tc.ink3),
                                        ),
                                    ],
                                  ),
                                ),
                                if (p.costPrice != null)
                                  Text(NumberFormat('#,##0.00').format(p.costPrice),
                                    style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                                        fontWeight: FontWeight.w600, color: tc.ink2)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import 'pos_model.dart';
import 'pos_provider.dart';

IconData _methodIcon(String method) {
  switch (method) {
    case 'card':
      return Icons.credit_card_rounded;
    case 'mobile_banking':
      return Icons.phone_iphone_rounded;
    case 'store_credit':
      return Icons.account_balance_wallet_outlined;
    default:
      return Icons.payments_outlined;
  }
}

class PosPaymentSheet extends StatefulWidget {
  const PosPaymentSheet({super.key});

  @override
  State<PosPaymentSheet> createState() => _PosPaymentSheetState();
}

class _PosPaymentSheetState extends State<PosPaymentSheet> {
  late double _amountDue;
  late List<PosPayment> _payments;
  late List<TextEditingController> _amountCtrls;
  late List<TextEditingController> _refCtrls;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountDue = context.read<PosProvider>().grandTotal;
    _payments = [PosPayment(method: 'cash', amount: _amountDue)];
    _amountCtrls = [
      TextEditingController(text: _amountDue.toStringAsFixed(2)),
    ];
    _refCtrls = [TextEditingController()];
  }

  @override
  void dispose() {
    for (final c in _amountCtrls) {
      c.dispose();
    }
    for (final c in _refCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  double get _totalPaid => _payments.fold(0.0, (s, p) => s + p.amount);
  double get _remaining {
    final v = _amountDue - _totalPaid;
    return double.parse(v.toStringAsFixed(2));
  }

  void _addPaymentRow() {
    setState(() {
      final remaining = _remaining > 0 ? _remaining : 0.0;
      _payments.add(PosPayment(method: 'cash', amount: remaining));
      _amountCtrls.add(TextEditingController(text: remaining.toStringAsFixed(2)));
      _refCtrls.add(TextEditingController());
    });
  }

  void _removePaymentRow(int i) {
    setState(() {
      _payments.removeAt(i);
      _amountCtrls.removeAt(i).dispose();
      _refCtrls.removeAt(i).dispose();
    });
  }

  void _pickMethod(int i) {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: tc.bg,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: posPaymentMethods.entries.map((e) {
            final selected = _payments[i].method == e.key;
            return ListTile(
              leading: Icon(_methodIcon(e.key), color: tc.ink2, size: 20),
              title: Text(e.value, style: AppText.body.copyWith(color: tc.ink)),
              trailing: selected
                  ? Icon(Icons.check_circle, color: tc.accent, size: 20)
                  : null,
              onTap: () {
                setState(() => _payments[i].method = e.key);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_remaining != 0 || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    final ok = await context.read<PosProvider>().completeSale(_payments);
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;
    final canSubmit = _remaining == 0 && !_isSubmitting;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 5,
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: tc.isDark
                      ? const Color(0x33FFFFFF)
                      : const Color(0x22000000),
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Payment',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 21,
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
                      alignment: Alignment.center,
                      child: Icon(Icons.close_rounded, size: 20, color: tc.ink2),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tc.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Amount Due', style: AppText.meta.copyWith(color: tc.ink3)),
                  Text(
                    _amountDue.toStringAsFixed(2),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: tc.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < _payments.length; i++) ...[
              _PaymentRow(
                tc: tc,
                index: i,
                payment: _payments[i],
                amountCtrl: _amountCtrls[i],
                refCtrl: _refCtrls[i],
                canRemove: _payments.length > 1,
                onPickMethod: () => _pickMethod(i),
                onAmountChanged: (v) => setState(
                  () => _payments[i].amount = double.tryParse(v) ?? 0,
                ),
                onRefChanged: (v) => _payments[i].referenceNo = v,
                onRemove: () => _removePaymentRow(i),
              ),
              const SizedBox(height: 10),
            ],
            GestureDetector(
              onTap: _addPaymentRow,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: tc.chipLine,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.field),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 16, color: tc.accent),
                    const SizedBox(width: 7),
                    Text(
                      'Add Payment Method',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: tc.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Paid', style: AppText.meta.copyWith(color: tc.ink3)),
                Text(
                  _totalPaid.toStringAsFixed(2),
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
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Remaining',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _remaining == 0 ? tc.emInk : tc.redInk,
                  ),
                ),
                Text(
                  _remaining.toStringAsFixed(2),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: _remaining == 0 ? tc.emInk : tc.redInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: canSubmit ? _submit : null,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: canSubmit ? tc.accent : tc.disabledBg,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  boxShadow: canSubmit
                      ? [
                          BoxShadow(
                            color: tc.accent.withValues(alpha: 0.25),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check,
                            size: 18,
                            color: canSubmit ? Colors.white : tc.disabledInk,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Complete Sale',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: canSubmit ? Colors.white : tc.disabledInk,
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

class _PaymentRow extends StatelessWidget {
  final ThemeColor tc;
  final int index;
  final PosPayment payment;
  final TextEditingController amountCtrl;
  final TextEditingController refCtrl;
  final bool canRemove;
  final VoidCallback onPickMethod;
  final ValueChanged<String> onAmountChanged;
  final ValueChanged<String> onRefChanged;
  final VoidCallback onRemove;

  const _PaymentRow({
    required this.tc,
    required this.index,
    required this.payment,
    required this.amountCtrl,
    required this.refCtrl,
    required this.canRemove,
    required this.onPickMethod,
    required this.onAmountChanged,
    required this.onRefChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tc.fieldBg,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onPickMethod,
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: tc.surface,
                      border: Border.all(color: tc.line),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(_methodIcon(payment.method), size: 16, color: tc.ink2),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            posPaymentMethods[payment.method] ?? payment.method,
                            style: AppText.body.copyWith(color: tc.ink, fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: tc.ink3),
                      ],
                    ),
                  ),
                ),
              ),
              if (canRemove) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onRemove,
                  child: Icon(Icons.close_rounded, size: 20, color: tc.redInk),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  onChanged: onAmountChanged,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: tc.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Amount',
                    hintStyle: TextStyle(color: tc.ph, fontSize: 14),
                    filled: true,
                    fillColor: tc.surface,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: tc.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: tc.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: tc.accent, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: refCtrl,
                  onChanged: onRefChanged,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: tc.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Ref #',
                    hintStyle: TextStyle(color: tc.ph, fontSize: 13),
                    filled: true,
                    fillColor: tc.surface,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: tc.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: tc.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: tc.accent, width: 1.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

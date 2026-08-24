import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/confirmation_modal.dart';
import '../customer/customer_model.dart';
import '../sales_history/sales_history_page.dart';
import 'pos_customer_picker_sheet.dart';
import 'pos_model.dart';
import 'pos_payment_sheet.dart';
import 'pos_provider.dart';

class PosCartPage extends StatefulWidget {
  const PosCartPage({super.key});

  @override
  State<PosCartPage> createState() => _PosCartPageState();
}

class _PosCartPageState extends State<PosCartPage> {
  late final TextEditingController _taxCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _shippingCtrl;
  late final TextEditingController _loyaltyCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    final p = context.read<PosProvider>();
    _taxCtrl = TextEditingController(
      text: p.taxPercent == 0 ? '' : _trim(p.taxPercent),
    );
    _discountCtrl = TextEditingController(
      text: p.discountInput == 0 ? '' : _trim(p.discountInput),
    );
    _shippingCtrl = TextEditingController(
      text: p.shippingAmount == 0 ? '' : _trim(p.shippingAmount),
    );
    _loyaltyCtrl = TextEditingController(
      text: p.loyaltyRedeem == 0 ? '' : '${p.loyaltyRedeem}',
    );
    _notesCtrl = TextEditingController(text: p.notes ?? '');
  }

  String _trim(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _taxCtrl.dispose();
    _discountCtrl.dispose();
    _shippingCtrl.dispose();
    _loyaltyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _openCustomerPicker() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => const PosCustomerPickerSheet(),
    );
  }

  void _confirmClear() {
    showConfirmationDialog(
      context: context,
      title: 'Clear Order',
      description: 'This will remove all items from the current order.',
      confirmText: 'Clear',
      onConfirm: () async {
        context.read<PosProvider>().clearCart();
        if (mounted) Navigator.pop(context);
      },
    );
  }

  void _openPayment() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => const PosPaymentSheet(),
    );
  }

  Future<void> _holdSale() async {
    final ok = await context.read<PosProvider>().holdCurrentSale();
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Consumer<PosProvider>(
      builder: (context, prov, _) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Scaffold(
            backgroundColor: tc.bg,
            body: SafeArea(
              child: Column(
                children: [
                  _CartHeader(itemCount: prov.cartCount, onClear: _confirmClear),
                  Expanded(
                    child: prov.cart.isEmpty
                        ? Center(
                            child: Text(
                              'Your cart is empty',
                              style: AppText.body.copyWith(color: tc.ink3),
                            ),
                          )
                        : SingleChildScrollView(
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.gutter,
                              16,
                              AppSpacing.gutter,
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CUSTOMER',
                                  style: AppText.label.copyWith(color: tc.ph),
                                ),
                                const SizedBox(height: 7),
                                _CustomerField(
                                  customer: prov.customer,
                                  onTap: _openCustomerPicker,
                                ),
                                const SizedBox(height: 18),
                                for (final item in prov.cart) ...[
                                  _CartLineCard(item: item),
                                  const SizedBox(height: 10),
                                ],
                                const SizedBox(height: 8),
                                _AdjustmentRow(
                                  label: 'TAX',
                                  controller: _taxCtrl,
                                  suffix: '%',
                                  onChanged: (v) => prov.setTaxPercent(
                                    double.tryParse(v) ?? 0,
                                  ),
                                ),
                                const SizedBox(height: 11),
                                _DiscountRow(
                                  controller: _discountCtrl,
                                  discountType: prov.discountType,
                                  onToggleType: () => prov.setDiscountType(
                                    prov.discountType == 'flat'
                                        ? 'percent'
                                        : 'flat',
                                  ),
                                  onChanged: (v) => prov.setDiscountInput(
                                    double.tryParse(v) ?? 0,
                                  ),
                                ),
                                const SizedBox(height: 11),
                                _AdjustmentRow(
                                  label: 'SHIPPING',
                                  controller: _shippingCtrl,
                                  suffix: '\$',
                                  onChanged: (v) => prov.setShippingAmount(
                                    double.tryParse(v) ?? 0,
                                  ),
                                ),
                                if (prov.customer != null) ...[
                                  const SizedBox(height: 16),
                                  _LoyaltyBlock(
                                    customer: prov.customer!,
                                    controller: _loyaltyCtrl,
                                    onConvert: () => prov.setLoyaltyRedeem(
                                      int.tryParse(_loyaltyCtrl.text) ?? 0,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),

                                Divider(color: tc.line, height: 20),

                                _TotalsBlock(prov: prov),
                                SizedBox(height: 10 + bottom),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: prov.cart.isEmpty
                ? null
                : _CartFooter(
                    bottom: bottom,
                    onHome: () => Navigator.pop(context),
                    onOrders: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SalesHistoryPage(),
                      ),
                    ),
                    onHold: _holdSale,
                    onCheckout: _openPayment,
                  ),
          ),
        );
      },
    );
  }
}

// ─── Header ─────────────────────────────────────────────────────────────────

class _CartHeader extends StatelessWidget {
  final int itemCount;
  final VoidCallback onClear;

  const _CartHeader({required this.itemCount, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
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
                border: Border.all(color: tc.chipLine),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left, size: 18, color: tc.ink),
                  const SizedBox(width: 2),
                  Text(
                    'POS',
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
          Expanded(
            child: Column(
              children: [
                Text(
                  'New Order',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: tc.ink,
                  ),
                ),
                Text(
                  '$itemCount item${itemCount == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tc.accent,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: itemCount == 0 ? null : onClear,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tc.surface,
                border: Border.all(color: tc.chipLine),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.delete_outline_rounded,
                size: 17,
                color: itemCount == 0 ? tc.disabledInk : tc.redInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Customer field ────────────────────────────────────────────────────────

class _CustomerField extends StatelessWidget {
  final CustomerEntity? customer;
  final VoidCallback onTap;

  const _CustomerField({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final hasCustomer = customer != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tc.fieldBg,
          border: Border.all(color: tc.line),
          borderRadius: BorderRadius.circular(AppRadius.field),
        ),
        child: Row(
          children: [
            Icon(Icons.person_outline_rounded, size: 18, color: tc.ink2),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                hasCustomer ? (customer?.name ?? '—') : 'Walk-in customer',
                style: AppText.body.copyWith(
                  color: hasCustomer ? tc.ink : tc.ph,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasCustomer && (customer?.phone ?? '').isNotEmpty) ...[
              Text(
                '· ${customer?.phone}',
                style: AppText.meta.copyWith(color: tc.ink3),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right, size: 16, color: tc.ink3),
          ],
        ),
      ),
    );
  }
}

// ─── Cart line card ─────────────────────────────────────────────────────────

class _CartLineCard extends StatelessWidget {
  final PosCartItem item;

  const _CartLineCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final prov = context.read<PosProvider>();
    final atCap = item.availableStock != null &&
        item.quantity >= item.availableStock!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.tile),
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
                      item.name,
                      style: AppText.rowTitle.copyWith(color: tc.ink, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.sku.isNotEmpty)
                      Text(
                        item.sku,
                        style: AppText.mono.copyWith(color: tc.ink3, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Text(
                item.lineTotal.toStringAsFixed(2),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: tc.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => prov.removeLine(item.productId),
                child: Icon(Icons.close_rounded, size: 20, color: tc.redInk),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _QtyCircle(
                    icon: Icons.remove,
                    onTap: () => prov.decrementQty(item.productId),
                    tc: tc,
                  ),
                  SizedBox(
                    width: 30,
                    child: Text(
                      '${item.quantity}',
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(
                        color: tc.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  _QtyCircle(
                    icon: Icons.add,
                    accent: true,
                    disabled: atCap,
                    onTap: atCap ? null : () => prov.incrementQty(item.productId),
                    tc: tc,
                  ),
                ],
              ),
              Text(
                '× ${item.unitPrice.toStringAsFixed(2)}',
                style: AppText.meta.copyWith(color: tc.ink3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyCircle extends StatelessWidget {
  final IconData icon;
  final bool accent;
  final bool disabled;
  final VoidCallback? onTap;
  final ThemeColor tc;

  const _QtyCircle({
    required this.icon,
    this.accent = false,
    this.disabled = false,
    required this.onTap,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    final bg = disabled
        ? tc.disabledBg
        : accent
            ? tc.accent
            : tc.iconSq;
    final iconColor = disabled
        ? tc.disabledInk
        : accent
            ? Colors.white
            : tc.ink2;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: iconColor),
      ),
    );
  }
}

// ─── Tax / discount rows ────────────────────────────────────────────────────

class _AdjustmentRow extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String suffix;
  final ValueChanged<String> onChanged;

  const _AdjustmentRow({
    required this.label,
    required this.controller,
    required this.suffix,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(label, style: AppText.label.copyWith(color: tc.ink3)),
        ),
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: tc.fieldBg,
              border: Border.all(color: tc.line),
              borderRadius: BorderRadius.circular(11),
            ),
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onChanged: onChanged,
              style: AppText.body.copyWith(color: tc.ink),
              decoration: InputDecoration(
                isDense: true,
                hintText: '0',
                hintStyle: AppText.body.copyWith(color: tc.ph),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 16,
          child: Text(suffix, style: AppText.meta.copyWith(color: tc.ink3)),
        ),
      ],
    );
  }
}

class _DiscountRow extends StatelessWidget {
  final TextEditingController controller;
  final String discountType;
  final VoidCallback onToggleType;
  final ValueChanged<String> onChanged;

  const _DiscountRow({
    required this.controller,
    required this.discountType,
    required this.onToggleType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text('DISCOUNT', style: AppText.label.copyWith(color: tc.ink3)),
        ),
        GestureDetector(
          onTap: onToggleType,
          child: Container(
            width: 44,
            height: 42,
            decoration: BoxDecoration(
              color: tc.iconSq,
              border: Border.all(color: tc.line),
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              discountType == 'percent' ? '%' : '\$',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: tc.ink2,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: tc.fieldBg,
              border: Border.all(color: tc.line),
              borderRadius: BorderRadius.circular(11),
            ),
            child: TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onChanged: onChanged,
              style: AppText.body.copyWith(color: tc.ink),
              decoration: InputDecoration(
                isDense: true,
                hintText: '0',
                hintStyle: AppText.body.copyWith(color: tc.ph),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 16,
          child: Text(
            discountType == 'percent' ? '%' : '\$',
            style: AppText.meta.copyWith(color: tc.ink3),
          ),
        ),
      ],
    );
  }
}

// ─── Loyalty ────────────────────────────────────────────────────────────────

class _LoyaltyBlock extends StatelessWidget {
  final CustomerEntity customer;
  final TextEditingController controller;
  final VoidCallback onConvert;

  const _LoyaltyBlock({
    required this.customer,
    required this.controller,
    required this.onConvert,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final available = double.tryParse(customer.loyaltyPoints ?? '0') ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: tc.accent.withValues(alpha: 0.06),
        border: Border.all(color: tc.accent.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Available Points', style: AppText.meta.copyWith(color: tc.ink2, fontWeight: FontWeight.w600)),
              Text(
                available.toStringAsFixed(2),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tc.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: tc.surface,
                    border: Border.all(color: tc.line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppText.body.copyWith(color: tc.ink),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: '0',
                      hintStyle: AppText.body.copyWith(color: tc.ph),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onConvert,
                child: Text(
                  'Convert',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: tc.accent,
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

// ─── Totals ─────────────────────────────────────────────────────────────────

class _TotalsBlock extends StatelessWidget {
  final PosProvider prov;

  const _TotalsBlock({required this.prov});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    String money(double v) {
      final neg = v < 0;
      return '${neg ? '-' : ''}\$${v.abs().toStringAsFixed(2)}';
    }

    Widget row(String label, double value, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.meta.copyWith(color: tc.ink3)),
          Text(
            money(value),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: color ?? tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    return Column(
      children: [
        row('Subtotal', prov.subtotal),
        row('Tax', prov.taxValue),
        row('Discount', -prov.discountValue, color: tc.redInk),
        row('Shipping', prov.shippingAmount),
        if (prov.loyaltyRedeem > 0)
          row('Loyalty redeemed', -prov.loyaltyValue, color: tc.redInk),
        Divider(color: tc.line, height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Grand Total',
              style: AppText.rowTitle.copyWith(color: tc.ink),
            ),
            Text(
              money(prov.grandTotal),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: tc.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Footer ─────────────────────────────────────────────────────────────────

class _CartFooter extends StatelessWidget {
  final double bottom;
  final VoidCallback onHome;
  final VoidCallback onOrders;
  final VoidCallback onHold;
  final VoidCallback onCheckout;

  const _CartFooter({
    required this.bottom,
    required this.onHome,
    required this.onOrders,
    required this.onHold,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 16),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(top: BorderSide(color: tc.line)),
      ),
      child: Row(
        children: [
          _FooterIconButton(icon: Icons.home_outlined, onTap: onHome, tc: tc),
          const SizedBox(width: 9),
          _FooterIconButton(icon: Icons.history_rounded, onTap: onOrders, tc: tc),
          const SizedBox(width: 9),
          _FooterIconButton(icon: Icons.pause_circle_outline_rounded, onTap: onHold, tc: tc),
          const SizedBox(width: 9),
          Expanded(
            child: GestureDetector(
              onTap: onCheckout,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: tc.accent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: tc.accent.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check, color: Colors.white, size: 16),
                    const SizedBox(width: 7),
                    Text(
                      'Checkout',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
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

class _FooterIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final ThemeColor tc;

  const _FooterIconButton({required this.icon, required this.onTap, required this.tc});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.chipLine),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 19, color: tc.ink2),
      ),
    );
  }
}

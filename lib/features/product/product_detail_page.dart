import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../core/constants/app_text.dart';
import '../brand/brand_provider.dart';
import '../category/category_provider.dart';
import '../unit/unit_provider.dart';
import 'product_model.dart';
import 'product_provider.dart';
import 'update_product.dart';

class ProductDetailPage extends StatelessWidget {
  final ProductEntity product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Scaffold(
      backgroundColor: tc.bg,
      body: SafeArea(
        child: Column(
          children: [
            _DetailHeader(
              onEdit: () => _openEdit(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter, 18, AppSpacing.gutter, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProductHero(product: product),
                    const SizedBox(height: 18),
                    _StockCards(product: product),
                    const SizedBox(height: 14),
                    _PricingCard(product: product),
                    const SizedBox(height: 14),
                    _AttributesCard(product: product),
                    if ((product.description ?? '').isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _DescriptionCard(description: product.description!),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _StickyEditButton(
        onEdit: () => _openEdit(context),
      ),
    );
  }

  void _openEdit(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(
              value: context.read<ProductProvider>()),
          ChangeNotifierProvider.value(
              value: context.read<CategoryProvider>()),
          ChangeNotifierProvider.value(
              value: context.read<BrandProvider>()),
          ChangeNotifierProvider.value(
              value: context.read<UnitProvider>()),
        ],
        child: UpdateProductSheet(product: product),
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _DetailHeader extends StatelessWidget {
  final VoidCallback onEdit;
  const _DetailHeader({required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter, 14, AppSpacing.gutter, 14),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(bottom: BorderSide(color: tc.line, width: 1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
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
              ],
            ),
          ),
          const SizedBox(width: 6),

          Expanded(
            child: Text(
              t.details,
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tc.accent,
                shape: BoxShape.circle,                
              ),
              child: const Icon(Icons.edit_outlined,
                  size: 17, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hero ─────────────────────────────────────────────────────────────────────

class _ProductHero extends StatelessWidget {
  final ProductEntity product;
  const _ProductHero({required this.product});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final isActive = product.status == 'active';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: tc.iconSq,
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: product.image != null && product.image!.isNotEmpty
              ? Image.network(
                  product.image!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Icon(
                    Icons.inventory_2_outlined,
                    size: 34,
                    color: tc.ink3,
                  ),
                )
              : Icon(Icons.inventory_2_outlined, size: 34, color: tc.ink3),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name ?? '',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  height: 1.15,
                  color: tc.ink,
                ),
              ),
              const SizedBox(height: 5),
              if (product.sku != null)
                Text(
                  product.sku!,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    color: tc.ink3,
                  ),
                ),
              const SizedBox(height: 9),
              Container(
                height: 23,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isActive
                      ? tc.vipInk.withValues(alpha: 0.10)
                      : tc.surface,
                  border: Border.all(
                    color: isActive
                        ? tc.vipInk.withValues(alpha: 0.40)
                        : tc.chipLine,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isActive ? tc.emDot : tc.ink3,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isActive ? t.active : t.inactive,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isActive ? tc.vipInk : tc.ink3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Stock cards ──────────────────────────────────────────────────────────────

class _StockCards extends StatelessWidget {
  final ProductEntity product;
  const _StockCards({required this.product});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final stockNum = product.currentStock ?? 0;
    final stockColor =
        (product.isOutOfStock || product.isLowStock || product.isNegativeStock)
            ? tc.redInk
            : tc.ink;

    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.7,
      children: [
        _StatCard(
          value: _fmt(context, stockNum),
          label: t.currentStock,
          valueColor: stockColor,
          badge: product.isLowStock
              ? _StatBadge(
                  label: t.low,
                  color: tc.redInk,
                  bg: tc.redInk.withValues(alpha: 0.10))
              : product.isOutOfStock
                  ? _StatBadge(
                      label: t.empty,
                      color: tc.redInk,
                      bg: tc.redInk.withValues(alpha: 0.10))
                  : null,
        ),
        _StatCard(
          value: _fmt(context, product.minStockLevel),
          label: t.minStockLevel,
        ),
        _StatCard(
          value: _fmt(context, product.openingStock),
          label: t.openingStock,
        ),
        _StatCard(
           value: _fmt(context, product.openingValue),
          label: t.openingValue,
        ),
      ],
    );
  }

  String _fmt(BuildContext context, num? value) {
    if (value == null) return '—';

    final locale = Localizations.localeOf(context).languageCode;

    if (value == value.roundToDouble()) {
      return NumberFormat.decimalPattern(locale).format(value.toInt());
    }

    return NumberFormat("#,##0.00", locale).format(value);
  }
}

class _StatBadge {
  final String label;
  final Color color;
  final Color bg;
  const _StatBadge(
      {required this.label, required this.color, required this.bg});
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color? valueColor;
  final _StatBadge? badge;

  const _StatCard({
    required this.value,
    required this.label,
    this.valueColor,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(15),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: valueColor ?? tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                    fontFamily: 'Inter', fontSize: 12, color: tc.ink3),
              ),
              if (badge != null) ...[
                const SizedBox(width: 7),
                Container(
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    color: badge!.bg,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badge!.label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: badge!.color,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Pricing card ─────────────────────────────────────────────────────────────

class _PricingCard extends StatelessWidget {
  final ProductEntity product;
  const _PricingCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final m = product.margin;
    final mp = product.marginPercent;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              t.pricing,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: tc.ink3,
              ),
            ),
          ),
          _PriceRow(
              label: t.costPrice, value: _fmt(context, product.costPrice), tc: tc),
          _PriceRow(
            label: t.retailPrice,
            value: _fmt(context, product.retailPrice),
            valueColor: tc.accent,
            isBold: true,
            tc: tc,
          ),
          _PriceRow(
              label: t.wholesalePrice,
              value: _fmt(context, product.wholesalePrice),
              tc: tc),
          _PriceRow(
              label: t.vipPrice, value: _fmt(context, product.vipPrice), tc: tc),
          if (m != null)
           _PriceRow(
              label: t.margin,
              value: mp != null
                  ? '${_fmt(context, m)} (${_fmt(context, mp)}%)'
                  : _fmt(context, m),
              valueColor: tc.emInk,
              tc: tc,
            ),

            _PriceRow(
              label: t.tax,
              value: product.taxRate != null
                  ? '${_fmt(context, product.taxRate)}% (${_taxTypeLabel(context, product.taxType)})'
                  : '—',
              tc: tc,
              isLast: true,
            ),
        ],
      ),
    );
  }

  String _fmt(BuildContext context, num? value) {
  if (value == null) return '—';

  final locale = Localizations.localeOf(context).languageCode;

  if (value == value.roundToDouble()) {
    return NumberFormat.decimalPattern(locale).format(value.toInt());
  }

  return NumberFormat("#,##0.00", locale).format(value);
}

  String _taxTypeLabel(BuildContext context, String? type) {

    final t = AppLocalizations.of(context)!;

    if (type == 'exclusive') return t.exclusive;
    if (type == 'inclusive') return t.inclusive;
    return type ?? '—';
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;
  final bool isLast;
  final ThemeColor tc;

  const _PriceRow({
    required this.label,
    required this.value,
    required this.tc,
    this.valueColor,
    this.isBold = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(top: BorderSide(color: tc.line2, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
                fontFamily: 'Inter', fontSize: 14, color: tc.ink2),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Attributes card ──────────────────────────────────────────────────────────

class _AttributesCard extends StatelessWidget {
  final ProductEntity product;
  const _AttributesCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final rows = [
      (t.sku, product.sku ?? '—', true),
      (t.barcode, product.barcode ?? '—', true),
      (t.category, product.categoryName ?? '—', false),
      (t.brand, product.brandName ?? '—', false),
      (t.unit, product.unitName ?? '—', false),
    ];

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: List.generate(rows.length, (i) {
          final (label, value, isMono) = rows[i];
          final isLast = i == rows.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : Border(
                      bottom: BorderSide(color: tc.line2, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: tc.ink3),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: isMono ? 'monospace' : 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tc.ink,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ─── Description card ─────────────────────────────────────────────────────────

class _DescriptionCard extends StatelessWidget {
  final String description;
  const _DescriptionCard({required this.description});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.description,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: tc.ph,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: tc.ink2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sticky edit button ───────────────────────────────────────────────────────

class _StickyEditButton extends StatelessWidget {
  final VoidCallback onEdit;
  const _StickyEditButton({required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, 14, AppSpacing.gutter, bottomPad + 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tc.bg.withValues(alpha: 0),
            tc.bg,
            tc.bg,
          ],
          stops: const [0, 0.4, 1],
        ),
      ),
      child: SizedBox(
        height: 54,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onEdit,
          style: ElevatedButton.styleFrom(
            backgroundColor: tc.accent,
            foregroundColor: Colors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
          ),
          child: Text(
            t.editProduct,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

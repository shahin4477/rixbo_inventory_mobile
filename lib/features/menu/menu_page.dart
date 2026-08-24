import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_search_field.dart';
import '../auth/auth_provider.dart';
import '../brand/brand_page.dart';
import '../category/category_page.dart';
import '../customer/customer_page.dart';
import '../damage_wastage/damage_wastage_page.dart';
import '../pos/pos_page.dart';
import '../product/product_page.dart';
import '../profile/profile_page.dart';
import '../purchases/purchases_page.dart';
import '../sales_history/sales_history_page.dart';
import '../stock_transfer/stock_transfer_page.dart';
import '../supplier/supplier_page.dart';
import '../branch/branch_page.dart';
import '../unit/unit_page.dart';

// ─── Icon background type ────────────────────────────────────────────────────

enum _BgType { retail, accent, iconSq, amber }

class _Item {
  final String id;
  final String label;
  final String asset;
  final _BgType bg;
  const _Item(this.id, this.label, this.asset, this.bg);
}

// ─── Page ────────────────────────────────────────────────────────────────────

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _ctrl = TextEditingController();

  final FocusNode _searchFocus = FocusNode();

  String _q = '';

  @override
  void dispose() {
    _searchFocus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _go(BuildContext ctx, String id) {
    _searchFocus.unfocus();

    final page = switch (id) {
      'pos' => const PosPage(showBackButton: true),
      'stock_transfer' => const StockTransferPage(showBackButton: true),
      'sales_history' => const SalesHistoryPage(),
      'purchases' => const PurchasesPage(),
      'suppliers' => const SupplierPage(),
      'damage' => const DamageWastagePage(),
      'products' => const ProductPage(),
      'categories' => const CategoryPage(),
      'brands' => const BrandPage(),
      'units' => const UnitPage(),
      'branches' => const BranchPage(),
      'customers' => const CustomerPage(),
      _ => null,
    };

    if (page != null) {
      Navigator.push(ctx, MaterialPageRoute(builder: (_) => page)).then((_) {
        FocusScope.of(ctx).unfocus();
      });
    }
  }

  String _initials(String? n) {
    if (n == null || n.isEmpty) return 'U';
    final p = n.trim().split(' ');
    return (p.length >= 2 ? '${p[0][0]}${p[1][0]}' : p[0][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final ops = [
      _Item(
        'pos',
        t.pos,
        'assets/icons/credit-card-convert.svg',
        _BgType.retail,
      ),
      _Item(
        'stock_transfer',
        t.stockTransfers,
        'assets/icons/rotate.svg',
        _BgType.accent,
      ),
      _Item(
        'sales_history',
        t.salesHistory,
        'assets/icons/document.svg',
        _BgType.iconSq,
      ),
      _Item('purchases', t.purchases, 'assets/icons/box.svg', _BgType.iconSq),
      _Item(
        'suppliers',
        t.suppliers,
        'assets/icons/users-group.svg',
        _BgType.iconSq,
      ),
      _Item(
        'damage',
        t.damageAndWastage,
        'assets/icons/trash.svg',
        _BgType.amber,
      ),
    ];

    final cat = [
      _Item('products', t.products, 'assets/icons/tag.svg', _BgType.iconSq),
      _Item(
        'categories',
        t.categories,
        'assets/icons/category.svg',
        _BgType.iconSq,
      ),
      _Item('brands', t.brands, 'assets/icons/pen-line.svg', _BgType.iconSq),
      _Item('units', t.units, 'assets/icons/filter.svg', _BgType.iconSq),
      _Item(
        'branches',
        t.branches,
        'assets/icons/users-group.svg',
        _BgType.iconSq,
      ),
    ];

    final top = MediaQuery.of(context).padding.top;
    // Header: topPadding + 14 (gap) + 38 (title) + 14 + 46 (search) + 14 (bottom)
    final headerH = top + 126.0;

    final auth = Provider.of<AuthProvider>(context);

    final query = _q.trim().toLowerCase();
    final filteredOps = query.isEmpty
        ? ops
        : ops.where((i) => i.label.toLowerCase().contains(query)).toList();
    final filteredCat = query.isEmpty
        ? cat
        : cat.where((i) => i.label.toLowerCase().contains(query)).toList();

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: tc.bg,
        body: Stack(
          children: [
            // ── Scrollable content ──────────────────────────────────────────
            CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: headerH)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.s18,
                    AppSpacing.gutter,
                    AppSpacing.s20,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Account card
                      _AccountCard(
                        initials: _initials(auth.userName),
                        name: auth.userName ?? 'User',
                        role: auth.userRole ?? '',
                        onTap: () async {
                          FocusManager.instance.primaryFocus?.unfocus();

                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfilePage(),
                            ),
                          );

                          if (!mounted) return;

                          _searchFocus.canRequestFocus = false;
                          FocusManager.instance.primaryFocus?.unfocus();

                          Future.delayed(const Duration(milliseconds: 50), () {
                            if (mounted) {
                              _searchFocus.canRequestFocus = true;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: AppSpacing.s20),

                      // Operations
                      if (filteredOps.isNotEmpty) ...[
                        Text(
                          t.operations,
                          style: AppText.label.copyWith(color: tc.ph),
                        ),
                        GridView.count(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.88,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: filteredOps
                              .map(
                                (item) => _GridCell(
                                  item: item,
                                  onTap: () => _go(context, item.id),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: AppSpacing.s20),
                      ],

                      // Catalog
                      if (filteredCat.isNotEmpty) ...[
                        Text(
                          t.catalog,
                          style: AppText.label.copyWith(color: tc.ph),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        _CatalogCard(
                          items: filteredCat,
                          onTap: (id) => _go(context, id),
                        ),
                      ],

                      // Empty search state
                      if (filteredOps.isEmpty &&
                          filteredCat.isEmpty &&
                          query.isNotEmpty) ...[
                        const SizedBox(height: 60),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/images/Nofilefound.svg',
                                width: 100,
                                height: 100,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                t.noDataFound,
                                style: AppText.meta.copyWith(color: tc.ph),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ]),
                  ),
                ),
              ],
            ),

            // ── Sticky blur header ───────────────────────────────────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: tc.blurHeaderBg,
                      border: Border(bottom: BorderSide(color: tc.line)),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      top + 14,
                      AppSpacing.gutter,
                      14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.menu,
                          style: AppText.title.copyWith(
                            color: tc.ink,
                            fontSize: 26,
                          ),
                        ),
                        const SizedBox(height: 14),
                        CustomSearchField(
                          height: 46,
                          hintText: t.search,
                          controller: _ctrl,
                          focusNode: _searchFocus,
                          onChanged: (value) {
                            setState(() => _q = value.toLowerCase());
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Widgets ─────────────────────────────────────────────────────────────────

class _AccountCard extends StatelessWidget {
  final String initials, name, role;
  final VoidCallback onTap;

  const _AccountCard({
    required this.initials,
    required this.name,
    required this.role,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: Border.all(color: tc.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A101214),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: tc.avatarBg,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: tc.emDot,
                      shape: BoxShape.circle,
                      border: Border.all(color: tc.surface, width: 2.5),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.rowTitle.copyWith(color: tc.ink)),
                  if (role.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '$role  ${t.viewProfile}',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: tc.ink3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 18, color: tc.ink3),
          ],
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  final _Item item;
  final VoidCallback onTap;

  const _GridCell({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    final iconBg = switch (item.bg) {
      _BgType.retail => tc.retailInk.withValues(alpha: 0.08),
      _BgType.accent => tc.accent.withValues(alpha: 0.10),
      _BgType.amber => tc.amberBg,
      _BgType.iconSq => tc.iconSq,
    };

    final iconColor = switch (item.bg) {
      _BgType.retail => tc.retailInk,
      _BgType.accent => tc.accent,
      _BgType.amber => tc.amberInk,
      _BgType.iconSq => tc.ink2,
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.tile),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(9),
              child: SvgPicture.asset(
                item.asset,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              item.label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: tc.ink,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogCard extends StatelessWidget {
  final List<_Item> items;
  final ValueChanged<String> onTap;

  const _CatalogCard({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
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
        children: [
          for (int i = 0; i < items.length; i++) ...[
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(items[i].id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      items[i].asset,
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(tc.ink2, BlendMode.srcIn),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        items[i].label,
                        style: AppText.body.copyWith(color: tc.ink),
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: tc.ink3),
                  ],
                ),
              ),
            ),
            if (i < items.length - 1)
              Divider(height: 1, thickness: 1, color: tc.line2),
          ],
        ],
      ),
    );
  }
}

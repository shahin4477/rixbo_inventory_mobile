import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_loader.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/custom_search_field.dart';
import '../../shared/widgets/custom_toaster.dart';
import '../brand/brand_model.dart';
import '../brand/brand_provider.dart';
import '../category/category_model.dart';
import '../category/category_provider.dart';
import 'pos_barcode_scanner_sheet.dart';
import 'pos_cart_page.dart';
import 'pos_held_sales_sheet.dart';
import 'pos_model.dart';
import 'pos_provider.dart';

class PosPage extends StatefulWidget {
  final bool showBackButton;

  const PosPage({super.key, this.showBackButton = false});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PosProvider>();
      provider.loadProducts(isRefresh: true);
      provider.startSyncListener();
      context.read<CategoryProvider>().loadCategories(isRefresh: true);
      context.read<BrandProvider>().loadBrands(isRefresh: true);
    });
  }

  @override
  void dispose() {
    context.read<PosProvider>().disposeSync();
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PosProvider>().loadProducts();
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<PosProvider>().loadProducts(isRefresh: true, search: value);
    });
  }

  Future<void> _openScanner() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const PosBarcodeScannerSheet(),
      ),
    );
    if (code == null || !mounted) return;
    final provider = context.read<PosProvider>();
    final product = await provider.scanByBarcode(code);
    if (!mounted) return;
    if (product != null) {
      provider.addToCart(product);
      AppToaster.success('${product.name ?? 'Product'} added to cart');
    } else {
      AppToaster.error('No product found for barcode $code');
    }
  }

  void _openHeldSales() {
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => const PosHeldSalesSheet(),
    );
  }

  void _openCategoryFilter() {
    final tc = ThemeColor.instance..update(context);
    final categories = context.read<CategoryProvider>().categories;
    final current = context.read<PosProvider>().categoryFilter;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => _CategoryFilterSheet(
        categories: categories,
        selectedId: current,
        onSelected: (id) => context.read<PosProvider>().setCategoryFilter(id),
      ),
    );
  }

  void _openBrandFilter() {
    final tc = ThemeColor.instance..update(context);
    final brands = context.read<BrandProvider>().brands;
    final current = context.read<PosProvider>().brandFilter;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => _BrandFilterSheet(
        brands: brands,
        selectedId: current,
        onSelected: (id) => context.read<PosProvider>().setBrandFilter(id),
      ),
    );
  }

  void _openCart() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const PosCartPage()));
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;
    final headerH = top + 160.0;

    return Consumer<PosProvider>(
      builder: (context, provider, _) {
        String categoryLabel = 'All Categories';
        if (provider.categoryFilter != null) {
          final matches = context
              .read<CategoryProvider>()
              .categories
              .where((c) => c.id == provider.categoryFilter);
          if (matches.isNotEmpty) {
            categoryLabel = matches.first.name ?? 'Category';
          }
        }
        String brandLabel = 'All Brands';
        if (provider.brandFilter != null) {
          final matches = context
              .read<BrandProvider>()
              .brands
              .where((b) => b.id == provider.brandFilter);
          if (matches.isNotEmpty) {
            brandLabel = matches.first.name ?? 'Brand';
          }
        }
        final products = provider.products;
        final t = AppLocalizations.of(context)!;

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Scaffold(
            backgroundColor: tc.bg,
            body: Stack(
              children: [
                CustomScrollView(
                  controller: _scrollController,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  cacheExtent: 800,
                  slivers: [
                    SliverToBoxAdapter(child: SizedBox(height: headerH)),
                    if (provider.isLoading && products.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 60),
                          child: CustomLoader(),
                        ),
                      )
                    else if (products.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 60),
                          child: Center(
                            child: Text(
                              'No products found',
                              style: AppText.body.copyWith(color: tc.ink3),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          14,
                          AppSpacing.gutter,
                          (provider.cart.isEmpty ? 20 : 100) + bottom,
                        ),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 11,
                            crossAxisSpacing: 11,
                            childAspectRatio: 0.72,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final p = products[i];
                              return _ProductCard(
                                key: ValueKey(p.id),
                                product: p,
                                onAdd: () => provider.addToCart(p),
                              );
                            },
                            childCount: products.length,
                            addAutomaticKeepAlives: false,
                          ),
                        ),
                      ),
                  ],
                ),

                // Sticky blurred header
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
                        padding: EdgeInsets.only(top: top + 14, bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.gutter,
                              ),
                              child: Row(
                                children: [
                                  if (widget.showBackButton) ...[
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
                                  ],
                                  Expanded(
                                    child: Text(
                                      t.pos,
                                       style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _openHeldSales,
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: tc.surface,
                                        border: Border.all(color: tc.chipLine),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.receipt_long_outlined,
                                        size: 18,
                                        color: tc.ink2,
                                      ),
                                    ),
                                  ),
                                  
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.gutter,
                                12,
                                AppSpacing.gutter,
                                0,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: CustomSearchField(
                                      height: 44,
                                      hintText: t.search,
                                      controller: _searchController,
                                      onChanged: _onSearchChanged,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: _openScanner,
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: tc.fieldBg,
                                        border: Border.all(color: tc.line),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.qr_code_scanner_rounded,
                                        size: 20,
                                        color: tc.ink2,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.gutter,
                                10,
                                AppSpacing.gutter,
                                0,
                              ),
                              child: Row(
                                children: [
                                  _FilterChip(
                                    label: categoryLabel,
                                    active: provider.categoryFilter != null,
                                    onTap: _openCategoryFilter,
                                    tc: tc,
                                  ),
                                  const SizedBox(width: 8),
                                  _FilterChip(
                                    label: brandLabel,
                                    active: provider.brandFilter != null,
                                    onTap: _openBrandFilter,
                                    tc: tc,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Sticky cart bar
                if (provider.cart.isNotEmpty)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [tc.bg.withValues(alpha: 0), tc.bg, tc.bg],
                          stops: const [0, 0.55, 1],
                        ),
                      ),
                      child: GestureDetector(
                        onTap: _openCart,
                        child: Container(
                          height: 60,
                          padding: const EdgeInsets.fromLTRB(16, 0, 9, 0),
                          decoration: BoxDecoration(
                            color: tc.ink,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: tc.ink.withValues(alpha: 0.24),
                                blurRadius: 26,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  const Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.white,
                                    size: 21,
                                  ),
                                  Positioned(
                                    top: -7,
                                    right: -8,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: tc.accent,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '${provider.cartCount}',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [                                
                                      const Text(
                                        'View order',
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                height: 44,
                                padding: const EdgeInsets.symmetric(horizontal: 18),
                                decoration: BoxDecoration(
                                  color: tc.accent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      provider.grandTotal.toStringAsFixed(2),
                                      style: const TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        fontFeatures: [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    const Icon(
                                      Icons.chevron_right,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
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
      },
    );
  }
}

// ─── Product card ───────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final PosProductEntity product;
  final VoidCallback onAdd;

  const _ProductCard({super.key, required this.product, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final outOfStock = product.outOfStock;
    final price = product.retailPrice ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(15),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: tc.iconSq,
                  child: product.image != null
                      ? Image.network(
                          product.image!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          gaplessPlayback: true,
                          cacheWidth:
                              (180 * MediaQuery.of(context).devicePixelRatio)
                                  .round(),
                          errorBuilder: (_, _, _) => Icon(
                            Icons.inventory_2_outlined,
                            color: tc.ink3,
                            size: 28,
                          ),
                        )
                      : Icon(Icons.inventory_2_outlined, color: tc.ink3, size: 28),
                ),
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    height: 19,
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      color: outOfStock ? tc.redInk : tc.ink,
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${product.stock ?? 0}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 10, 11, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name ?? '—',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: tc.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if ((product.sku ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      product.sku!,
                      style: AppText.mono.copyWith(color: tc.ink3, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      price.toStringAsFixed(2),
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: tc.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    GestureDetector(
                      onTap: outOfStock ? null : onAdd,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: outOfStock ? tc.disabledBg : tc.accent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.add,
                          size: 18,
                          color: outOfStock ? tc.disabledInk : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter chip ─────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final ThemeColor tc;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? tc.ink : tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: active ? null : Border.all(color: tc.chipLine),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : tc.ink2,
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: active ? Colors.white : tc.ink3,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Category filter sheet ──────────────────────────────────────────────────

class _CategoryFilterSheet extends StatelessWidget {
  final List<CategoryEntity> categories;
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  const _CategoryFilterSheet({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: tc.isDark ? const Color(0x33FFFFFF) : const Color(0x22000000),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 14, AppSpacing.gutter, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text('Category', style: AppText.sectionHead.copyWith(color: tc.ink)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, color: tc.ink3, size: 20),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, 4, AppSpacing.gutter, bottom + 16),
              children: [
                _row(context, tc, 'All Categories', null),
                for (final c in categories)
                  if (c.syncStatus != 'deleted') _row(context, tc, c.name ?? '—', c.id),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ThemeColor tc, String label, int? id) {
    final isSelected = selectedId == id;
    return InkWell(
      onTap: () {
        onSelected(id);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.body.copyWith(
                  color: tc.ink,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check, size: 18, color: tc.accent),
          ],
        ),
      ),
    );
  }
}

// ─── Brand filter sheet ─────────────────────────────────────────────────────

class _BrandFilterSheet extends StatelessWidget {
  final List<BrandEntity> brands;
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  const _BrandFilterSheet({
    required this.brands,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: tc.isDark ? const Color(0x33FFFFFF) : const Color(0x22000000),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 14, AppSpacing.gutter, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text('Brand', style: AppText.sectionHead.copyWith(color: tc.ink)),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, color: tc.ink3, size: 20),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.fromLTRB(AppSpacing.gutter, 4, AppSpacing.gutter, bottom + 16),
              children: [
                _row(context, tc, 'All Brands', null),
                for (final b in brands)
                  if (b.syncStatus != 'deleted') _row(context, tc, b.name ?? '—', b.id),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ThemeColor tc, String label, int? id) {
    final isSelected = selectedId == id;
    return InkWell(
      onTap: () {
        onSelected(id);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.body.copyWith(
                  color: tc.ink,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check, size: 18, color: tc.accent),
          ],
        ),
      ),
    );
  }
}

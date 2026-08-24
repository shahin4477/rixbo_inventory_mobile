import 'dart:async';
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/confirmation_modal.dart';
import '../../shared/widgets/custom_loader.dart';
import '../../shared/widgets/custom_search_field.dart';
import '../../shared/widgets/no_file_found.dart';
import '../brand/brand_provider.dart';
import '../category/category_provider.dart';
import '../unit/unit_provider.dart';
import 'create_product.dart';
import 'update_product.dart';
import 'product_detail_page.dart';
import 'product_model.dart';
import 'product_provider.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  ProductProvider? _provider;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _provider = context.read<ProductProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadProducts(isRefresh: true);
      if (mounted) _provider!.startSyncListener();
      // Ensure pickers have data
      context.read<CategoryProvider>().loadCategories(isRefresh: true);
      context.read<BrandProvider>().loadBrands(isRefresh: true);
      context.read<UnitProvider>().loadUnits(isRefresh: true);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _provider!.loadProducts();
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider!.loadProducts(isRefresh: true, search: value);
    });
  }

  @override
  void dispose() {
    _provider?.disposeSync();
    _scrollController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Scaffold(
        backgroundColor: tc.bg,
        body: SafeArea(
          child: Column(
            children: [
              _ProductHeader(onAddNew: _openCreate),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  14,
                  AppSpacing.gutter,
                  0,
                ),
                child: CustomSearchField(
                  height: 46,
                  hintText: t.search,
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                ),
              ),
              const SizedBox(height: 10),

              _FilterChips(),

              const SizedBox(height: 10),
              Expanded(
                child: Consumer<ProductProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.products.isEmpty) {
                      return const Center(child: CustomLoader());
                    }
                    if (prov.products.isEmpty) {
                      return NoDataFoundWidget(
                        svgAssetPath: 'assets/images/Nofilefound.svg',
                        message: t.noDataFound,
                        messageTextStyle: AppText.body.copyWith(color: tc.ink3),
                      );
                    }
                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadProducts(isRefresh: true),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            ...List.generate(prov.products.length, (i) {
                              final p = prov.products[i];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 10,
                                  left: AppSpacing.gutter,
                                  right: AppSpacing.gutter,
                                ),
                                child: _ProductCard(
                                  product: p,
                                  onTap: () => _showOptionsSheet(p),
                                  onOptions: () => _showOptionsSheet(p),
                                ),
                              );
                            }),
                            const SizedBox(height: 20),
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
      ),
    );
  }

  void _openDetail(ProductEntity product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<ProductProvider>(),
          child: ProductDetailPage(product: product),
        ),
      ),
    );
  }

  void _showOptionsSheet(ProductEntity product) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ProductOptionsSheet(
        product: product,
        onView: () {
          Navigator.pop(context);
          _openDetail(product);
        },
        onEdit: () {
          Navigator.pop(context);
          _openUpdate(product);
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(product);
        },
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openCreate() {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: context.read<ProductProvider>()),
          ChangeNotifierProvider.value(value: context.read<CategoryProvider>()),
          ChangeNotifierProvider.value(value: context.read<BrandProvider>()),
          ChangeNotifierProvider.value(value: context.read<UnitProvider>()),
        ],
        child: const CreateProductSheet(),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openUpdate(ProductEntity product) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: context.read<ProductProvider>()),
          ChangeNotifierProvider.value(value: context.read<CategoryProvider>()),
          ChangeNotifierProvider.value(value: context.read<BrandProvider>()),
          ChangeNotifierProvider.value(value: context.read<UnitProvider>()),
        ],
        child: UpdateProductSheet(product: product),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _confirmDelete(ProductEntity product) {
    FocusManager.instance.primaryFocus?.unfocus();

    final t = AppLocalizations.of(context)!;

    showConfirmationDialog(
      context: context,
      title: t.delete,
      description: t.areYouSureYouWantToExecuteThisAction,
      confirmText: t.delete,
      iconPath: 'assets/icons/trash.svg',
      isSvg: true,
      onConfirm: () async =>
          context.read<ProductProvider>().deleteProduct(product),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _ProductHeader extends StatelessWidget {
  final VoidCallback onAddNew;
  const _ProductHeader({required this.onAddNew});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        14,
        AppSpacing.gutter,
        14,
      ),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(bottom: BorderSide(color: tc.line, width: 1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              Navigator.maybePop(context);
            },
            child: SvgPicture.asset(
              'assets/icons/angle-left.svg',
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(tc.ink, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              t.products,
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),

          // Export icon
          GestureDetector(
            onTap: onAddNew,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: tc.accent,
                borderRadius: BorderRadius.circular(AppRadius.chip),               
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    t.addNew,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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
}

// ─── Filter chips ─────────────────────────────────────────────────────────────

class _FilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Consumer<ProductProvider>(
      builder: (_, prov, _) {
        final total = prov.totalCount;
        final locale = Localizations.localeOf(context).languageCode;
        final formattedTotal = NumberFormat.decimalPattern(
          locale,
        ).format(total);
        final chips = [
          (ProductFilter.all, t.all, '$formattedTotal'),
          (ProductFilter.active, t.active, null),
          (ProductFilter.inactive, t.inactive, null),
          (ProductFilter.lowStock, t.lowStock, null),
        ];

        return SizedBox(
          height: 34,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            itemCount: chips.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final (filter, label, count) = chips[i];
              final active = prov.filter == filter;
              return GestureDetector(
                onTap: () => prov.setFilter(filter),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  decoration: BoxDecoration(
                    color: active ? tc.ink : tc.surface,
                    border: active ? null : Border.all(color: tc.chipLine),
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Row(
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : tc.ink2,
                        ),
                      ),
                      if (count != null) ...[
                        const SizedBox(width: 5),
                        Text(
                          count,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: active
                                ? Colors.white.withValues(alpha: 0.55)
                                : tc.ink3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ─── Product card ─────────────────────────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onOptions;

  const _ProductCard({
    required this.product,
    required this.onTap,
    required this.onOptions,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final stockBadge = _stockBadge(context, tc);
    final statusBadge = _statusBadge(context, tc);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.line, width: 1),
          borderRadius: BorderRadius.circular(AppRadius.card),        
        ),
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product image / fallback
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tc.iconSq,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: product.image != null && product.image!.isNotEmpty
                      ? Image.network(
                          product.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.inventory_2_outlined,
                            size: 20,
                            color: tc.ink3,
                          ),
                        )
                      : Icon(
                          Icons.inventory_2_outlined,
                          size: 20,
                          color: tc.ink3,
                        ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name ?? '',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                          color: tc.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (product.sku != null && product.sku!.isNotEmpty)
                            product.sku!,
                        ].join(' · '),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: tc.ink3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // 3-dot button
                GestureDetector(
                  onTap: onOptions,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tc.iconSq,
                      border: Border.all(color: tc.line),
                      borderRadius: BorderRadius.circular(AppRadius.chip),
                    ),
                    alignment: Alignment.center,
                    child: Icon(Icons.more_vert, size: 18, color: tc.ink3),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: tc.line2, height: 1, thickness: 1),
            const SizedBox(height: 12),

            Row(
              children: [
                Text(
                  t.price,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.1,
                    color: tc.ink,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _formatPrice(context, product.retailPrice),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                      color: tc.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                stockBadge,

                const SizedBox(width: 8),
                statusBadge,
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stockBadge(BuildContext context, ThemeColor tc) {
    final t = AppLocalizations.of(context)!;

    final locale = Localizations.localeOf(context).languageCode;
    final currentStock = NumberFormat.decimalPattern(
      locale,
    ).format(product.currentStock);

    if (product.isOutOfStock) {
      return _Badge(
        label: t.outOfStock,
        bg: tc.redInk.withValues(alpha: 0.10),
        textColor: tc.redInk,
      );
    }
    if (product.isLowStock) {
      return _Badge(
        label: '${t.stock} $currentStock',
        bg: tc.redInk.withValues(alpha: 0.10),
        textColor: tc.redInk,
      );
    }
    if (product.isNegativeStock) {
      return _Badge(
        label: '${t.stock} $currentStock',
        bg: tc.redInk.withValues(alpha: 0.10),
        textColor: tc.redInk,
      );
    }
    return _Badge(
      label: '${t.stock} $currentStock',
      bg: tc.iconSq,
      textColor: tc.ink3,
    );
  }

  Widget _statusBadge(BuildContext context, ThemeColor tc) {
    final t = AppLocalizations.of(context)!;

    final isActive = product.status == 'active';
    return _Badge(
      label: isActive ? t.active : t.inactive,
      bg: isActive ? tc.vipInk.withValues(alpha: 0.10) : tc.surface,
      textColor: isActive ? tc.vipInk : tc.ink3,
      borderColor: isActive ? tc.vipInk.withValues(alpha: 0.40) : tc.chipLine,
    );
  }

  String _formatPrice(BuildContext context, double? price) {
    if (price == null) return '—';

    final locale = Localizations.localeOf(context).languageCode;

    final formatter = NumberFormat.decimalPattern(locale);

    if (price == price.roundToDouble()) {
      return formatter.format(price.toInt());
    }

    return NumberFormat("#,##0.00", locale).format(price);
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color textColor;
  final Color? borderColor;

  const _Badge({
    required this.label,
    required this.bg,
    required this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 19,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

// ─── Options action sheet ─────────────────────────────────────────────────────

class _ProductOptionsSheet extends StatelessWidget {
  final ProductEntity product;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductOptionsSheet({
    required this.product,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPad + 14),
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
          const SizedBox(height: 14),

          // Product info chip
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
            
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: tc.iconSq,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: product.image != null && product.image!.isNotEmpty
                      ? Image.network(
                          product.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.inventory_2_outlined,
                            size: 18,
                            color: tc.ink3,
                          ),
                        )
                      : Icon(
                          Icons.inventory_2_outlined,
                          size: 18,
                          color: tc.ink3,
                        ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name ?? '',
                        style: AppText.rowTitle.copyWith(color: tc.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (product.sku != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          product.sku!,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: tc.ink3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),

          // View + Edit actions
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0E101214),
                  blurRadius: 30,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                _SheetRow(
                  icon: Icons.visibility_outlined,
                  label: t.viewDetails,
                  iconColor: tc.ink2,
                  textColor: tc.ink,
                  onTap: onView,
                ),
                Divider(color: tc.line2, height: 1, thickness: 1, indent: 52),
                _SheetRow(
                  icon: Icons.edit_outlined,
                  label: t.edit,
                  iconColor: tc.ink2,
                  textColor: tc.ink,
                  onTap: onEdit,
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),

          // Delete
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0E101214),
                  blurRadius: 30,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: _SheetRow(
              icon: Icons.delete_outline_rounded,
              label: t.delete,
              iconColor: tc.redInk,
              textColor: tc.redInk,
              onTap: onDelete,
            ),
          ),
          const SizedBox(height: 9),

          // Cancel
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0E101214),
                    blurRadius: 30,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                t.cancel,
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

class _SheetRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onTap;

  const _SheetRow({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 19, color: iconColor),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

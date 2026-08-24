import 'dart:async';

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
import 'category_model.dart';
import 'category_provider.dart';
import 'create_category.dart';
import 'update_category.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  CategoryProvider? _provider;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _provider = context.read<CategoryProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadCategories(isRefresh: true);
      if (mounted) _provider!.startSyncListener();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      _provider!.loadCategories();
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider!.loadCategories(isRefresh: true, search: value);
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryHeader(onAddNew: _openCreate),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  14,
                  AppSpacing.gutter,
                  0,
                ),
                child: Column(
                  children: [
                    CustomSearchField(
                      height: 46,
                      hintText: t.search,
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<CategoryProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.categories.isEmpty) {
                      return const Center(child: CustomLoader());
                    }

                    if (prov.categories.isEmpty) {
                      return NoDataFoundWidget(
                        svgAssetPath: 'assets/images/Nofilefound.svg',
                        message: t.noDataFound,
                        messageTextStyle: AppText.body.copyWith(color: tc.ink3),
                      );
                    }

                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadCategories(isRefresh: true),
                      child: ListView.builder(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          4,
                          AppSpacing.gutter,
                          20,
                        ),
                        itemCount: prov.categories.length,
                        itemBuilder: (_, i) {
                          final cat = prov.categories[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _CategoryCard(
                              category: cat,
                              onTap: () => _showOptionsSheet(cat),
                              onEdit: () => _openUpdate(cat),
                              onDelete: () => _confirmDelete(cat),
                            ),
                          );
                        },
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

  void _showOptionsSheet(CategoryEntity cat) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _CategoryOptionsSheet(
        category: cat,
        onEdit: () {
          Navigator.pop(context);
          _openUpdate(cat);
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(cat);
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
    final provider = context.read<CategoryProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const CreateCategorySheet(),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openUpdate(CategoryEntity cat) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    final provider = context.read<CategoryProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateCategorySheet(category: cat),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _confirmDelete(CategoryEntity cat) {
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
          context.read<CategoryProvider>().deleteCategory(cat),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _CategoryHeader extends StatelessWidget {
  final VoidCallback onAddNew;

  const _CategoryHeader({required this.onAddNew});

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
            onTap: () => Navigator.maybePop(context),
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
              t.categories,
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),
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
                      fontSize: 13,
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

// ─── Category card ────────────────────────────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final CategoryEntity category;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final isRoot = category.parentId == null;
    final desc = category.description ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.line, width: 1),
          borderRadius: BorderRadius.circular(AppRadius.card),     
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isRoot ? tc.accent.withValues(alpha: 0.10) : tc.iconSq,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.folder_outlined,
                size: 20,
                color: isRoot ? tc.accent : tc.ink2,
              ),
            ),
            const SizedBox(width: 12),
            // Name + meta
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name ?? '',
                    style: AppText.rowTitle.copyWith(color: tc.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (category.parentName != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '↳ ${category.parentName}',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: tc.ink3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (desc.isNotEmpty) ...[
                    SizedBox(height: category.parentName != null ? 2 : 4),
                    Text(
                      desc,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: tc.ink3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            // 3-dot
            GestureDetector(
              onTap: onTap,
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
      ),
    );
  }
}

// ─── Options action sheet ─────────────────────────────────────────────────────

class _CategoryOptionsSheet extends StatelessWidget {
  final CategoryEntity category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryOptionsSheet({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final isRoot = category.parentId == null;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad + 16),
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

          // Category info card
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isRoot
                        ? tc.accent.withValues(alpha: 0.10)
                        : tc.iconSq,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.folder_outlined,
                    size: 20,
                    color: isRoot ? tc.accent : tc.ink2,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name ?? '',
                        style: AppText.rowTitle.copyWith(color: tc.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (category.parentName != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          '↳ ${category.parentName}',
                          style: AppText.meta.copyWith(color: tc.ink3),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ] else if ((category.description ?? '').isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          category.description!,
                          style: AppText.meta.copyWith(color: tc.ink3),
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
          const SizedBox(height: 10),

          // Actions card
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SheetActionRow(
                  icon: Icons.edit_outlined,
                  label: t.edit,
                  iconColor: tc.ink2,
                  textColor: tc.ink,
                  onTap: onEdit,
                ),
                Divider(color: tc.line2, height: 1, thickness: 1, indent: 52),
                _SheetActionRow(
                  icon: Icons.delete_outline_rounded,
                  label: t.delete,
                  iconColor: tc.redInk,
                  textColor: tc.redInk,
                  onTap: onDelete,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Cancel
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              alignment: Alignment.center,
              child: Text(
                t.cancel,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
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

class _SheetActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onTap;

  const _SheetActionRow({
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
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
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

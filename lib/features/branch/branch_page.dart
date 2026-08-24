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
import 'branch_model.dart';
import 'branch_provider.dart';
import 'create_branch.dart';
import 'update_branch.dart';

class BranchPage extends StatefulWidget {
  const BranchPage({super.key});

  @override
  State<BranchPage> createState() => _BranchPageState();
}

class _BranchPageState extends State<BranchPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  BranchProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<BranchProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadBranches(isRefresh: true);
      if (mounted) _provider!.startSyncListener();
    });
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider!.loadBranches(isRefresh: true, search: value);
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
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: tc.bg,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BranchHeader(onAddNew: _openCreate),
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
                child: Consumer<BranchProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.branches.isEmpty) {
                      return const Center(child: CustomLoader());
                    }

                    if (prov.branches.isEmpty) {
                      return NoDataFoundWidget(
                        svgAssetPath: 'assets/images/Nofilefound.svg',
                        message: t.noDataFound,
                        messageTextStyle: AppText.body.copyWith(color: tc.ink3),
                      );
                    }

                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadBranches(isRefresh: true),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            ...List.generate(prov.branches.length, (i) {
                              final branch = prov.branches[i];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 12,
                                  left: AppSpacing.gutter,
                                  right: AppSpacing.gutter,
                                ),
                                child: _BranchCard(
                                  branch: branch,
                                  onTap: () => _showOptionsSheet(branch),
                                  onEdit: () => _openUpdate(branch),
                                  onDelete: () => _confirmDelete(branch),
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

  void _showOptionsSheet(BranchEntity branch) {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _BranchOptionsSheet(
        branch: branch,
        onEdit: () {
          Navigator.pop(context);
          _openUpdate(branch);
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(branch);
        },
      ),
    ).then((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  void _openCreate() {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    final provider = context.read<BranchProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const CreateBranchSheet(),
      ),
    ).then((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  void _openUpdate(BranchEntity branch) {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    final provider = context.read<BranchProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateBranchSheet(branch: branch),
      ),
    ).then((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  void _confirmDelete(BranchEntity branch) {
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
          context.read<BranchProvider>().deleteBranch(branch),
    ).then((_) {
      if (mounted) FocusManager.instance.primaryFocus?.unfocus();
    });
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _BranchHeader extends StatelessWidget {
  final VoidCallback onAddNew;

  const _BranchHeader({required this.onAddNew});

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
              t.branches,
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

// ─── Branch Card ──────────────────────────────────────────────────────────────

class _BranchCard extends StatelessWidget {
  final BranchEntity branch;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BranchCard({
    required this.branch,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final isActive = branch.status == 'active';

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
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tc.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                branch.isWarehouse
                    ? Icons.warehouse_outlined
                    : Icons.store_outlined,
                size: 20,
                color: tc.accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.name ?? '',
                    style: AppText.rowTitle.copyWith(color: tc.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [                     
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isActive ? tc.emBg : tc.amberBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.chip),
                        ),
                        child: Text(
                          isActive ? t.active : t.inactive,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isActive ? tc.emInk : tc.amberInk,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                ],
              ),
            ),
            const SizedBox(width: 4),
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

class _BranchOptionsSheet extends StatelessWidget {
  final BranchEntity branch;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _BranchOptionsSheet({
    required this.branch,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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

          // Branch info card
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tc.accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    branch.isWarehouse
                        ? Icons.warehouse_outlined
                        : Icons.store_outlined,
                    size: 20,
                    color: tc.accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branch.name ?? '',
                        style: AppText.rowTitle.copyWith(color: tc.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if ((branch.code ?? '').isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          branch.code!,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: tc.ink3,
                          ),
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

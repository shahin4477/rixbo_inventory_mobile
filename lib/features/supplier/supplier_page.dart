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

import 'supplier_model.dart';
import 'supplier_provider.dart';
import 'create_supplier.dart';
import 'update_supplier.dart';
import 'supplier_detail_page.dart';

class SupplierPage extends StatefulWidget {
  const SupplierPage({super.key});

  @override
  State<SupplierPage> createState() => _SupplierPageState();
}

class _SupplierPageState extends State<SupplierPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;
  SupplierProvider? _provider;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _provider = context.read<SupplierProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadSupplier(isRefresh: true);
      if (mounted) _provider!.startSyncListener();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _provider!.loadSupplier();
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider!.loadSupplier(isRefresh: true, search: value);
    });
  }

  @override
  void dispose() {
    _searchFocus.dispose();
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
              _SupplierHeader(onAddNew: _openCreate),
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
                      focusNode: _searchFocus,
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                    ),
                    const SizedBox(height: 12),
                    Consumer<SupplierProvider>(
                      builder: (_, prov, _) => _FilterChipsRow(
                        current: prov.statusFilter,
                        total: prov.totalCount,
                        onChanged: prov.setFilter,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<SupplierProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.supplier.isEmpty) {
                      return const Center(child: CustomLoader());
                    }

                    if (prov.supplier.isEmpty) {
                      return NoDataFoundWidget(
                        svgAssetPath: 'assets/images/Nofilefound.svg',
                        message: t.noDataFound,
                        messageTextStyle: AppText.body.copyWith(color: tc.ink3),
                      );
                    }

                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadSupplier(isRefresh: true),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            ...List.generate(prov.supplier.length, (index) {
                              final s = prov.supplier[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 12,
                                  left: AppSpacing.gutter,
                                  right: AppSpacing.gutter,
                                ),
                                child: _SupplierCard(
                                  supplier: s,
                                  onTap: () => _showOptionsSheet(s),
                                  onViewDetails: () => _openDetail(s),
                                  onEdit: () => _openUpdate(s),
                                  onDelete: () => _confirmDelete(s),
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

  void _showOptionsSheet(SupplierEntity s) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _SupplierOptionsSheet(
        supplier: s,
        onViewDetails: () {
          Navigator.pop(context);
          _openDetail(s);
        },
        onEdit: () {
          Navigator.pop(context);
          _openUpdate(s);
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(s);
        },
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openDetail(SupplierEntity c) {
    FocusManager.instance.primaryFocus?.unfocus();

    final provider = context.read<SupplierProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: SupplierDetailPage(supplier: c),
        ),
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
    final provider = context.read<SupplierProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const CreateSupplierSheet(),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openUpdate(SupplierEntity s) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    final provider = context.read<SupplierProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateSupplierSheet(supplier: s),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _confirmDelete(SupplierEntity s) {
    FocusManager.instance.primaryFocus?.unfocus();

    final t = AppLocalizations.of(context)!;

    showConfirmationDialog(
      context: context,
      title: t.delete,
      description: t.areYouSureYouWantToExecuteThisAction,
      confirmText: t.delete,
      iconPath: 'assets/icons/trash.svg',
      onConfirm: () async => context.read<SupplierProvider>().deleteSupplier(s),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _SupplierHeader extends StatelessWidget {
  final VoidCallback onAddNew;

  const _SupplierHeader({required this.onAddNew});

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
              t.suppliers,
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

// ─── Filter chips ─────────────────────────────────────────────────────────────

class _FilterChipsRow extends StatelessWidget {
  final String current;
  final int total;
  final void Function(String) onChanged;

  const _FilterChipsRow({
    required this.current,
    required this.total,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final locale = Localizations.localeOf(context).languageCode;
    final formattedTotal = NumberFormat.decimalPattern(locale).format(total);

    final labels = [
      '${t.all} $formattedTotal',
      t.active,
      t.inactive,
      t.hasBalance,
    ];

    final values = ['all', 'active', 'inactive', 'hasBalance'];

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final isActive = current == values[i];
          return GestureDetector(
            onTap: () => onChanged(values[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isActive ? tc.ink : tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.chip),
                border: isActive ? null : Border.all(color: tc.chipLine),
              ),
              alignment: Alignment.center,
              child: Text(
                labels[i],
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive ? tc.bg : tc.ink2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Supplier card ────────────────────────────────────────────────────────────

class _SupplierCard extends StatelessWidget {
  final SupplierEntity supplier;
  final VoidCallback onTap;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SupplierCard({
    required this.supplier,
    required this.onTap,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final isActive = supplier.status == 'active';
    final initials = _initials(supplier.name ?? '');
    final avatarColor = _avatarColor(supplier.name ?? '');
    final balance = double.tryParse(supplier.currentBalance ?? '0') ?? 0;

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
                // Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: avatarColor.withValues(
                      alpha: tc.isDark ? 0.25 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: avatarColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Name + Company
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              supplier.name ?? '',
                              style: AppText.rowTitle.copyWith(color: tc.ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusPill(isActive: isActive),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supplier.companyName ?? '',
                        style: AppText.meta.copyWith(color: tc.ink3),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // 3-dot menu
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
            const SizedBox(height: 12),
            Divider(color: tc.line2, height: 1, thickness: 1),
            const SizedBox(height: 12),
            // Phone + Balance
            Row(
              children: [
                Icon(Icons.phone_outlined, size: 14, color: tc.ink3),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    supplier.phone ?? '—',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: tc.ink2,
                    ),
                  ),
                ),
                Text(
                  _formatBalance(balance),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: balance > 0
                        ? tc.amberInk
                        : balance < 0
                        ? tc.redInk
                        : tc.ink3,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFF2B50E0),
      Color(0xFF10A36B),
      Color(0xFFC98A2B),
      Color(0xFFD1453B),
      Color(0xFF7C3AED),
      Color(0xFF0891B2),
      Color(0xFFDB2777),
      Color(0xFF059669),
    ];
    if (name.isEmpty) return colors[0];
    final hash = name.codeUnits.fold(0, (prev, c) => prev + c);
    return colors[hash % colors.length];
  }

  String _formatBalance(double balance) {
    final abs = balance.abs();
    final formatted = abs == abs.truncateToDouble()
        ? '${abs.toInt()}.00'
        : abs.toStringAsFixed(2);
    return balance < 0 ? '-$formatted' : formatted;
  }
}

// ─── Status pill ──────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final bool isActive;

  const _StatusPill({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final dotColor = isActive ? tc.emDot : tc.ink3;
    final textColor = isActive ? tc.emInk : tc.ink3;
    final bgColor = isActive
        ? tc.emBg
        : (tc.isDark ? const Color(0x1AFFFFFF) : const Color(0x0F101214));

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            isActive ? t.active : t.inactive,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Options action sheet ─────────────────────────────────────────────────────

class _SupplierOptionsSheet extends StatelessWidget {
  final SupplierEntity supplier;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _SupplierOptionsSheet({
    required this.supplier,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color _avatarColor(String name) {
    const colors = [
      Color(0xFF2B50E0),
      Color(0xFF10A36B),
      Color(0xFFC98A2B),
      Color(0xFFD1453B),
      Color(0xFF7C3AED),
      Color(0xFF0891B2),
      Color(0xFFDB2777),
      Color(0xFF059669),
    ];
    if (name.isEmpty) return colors[0];
    final hash = name.codeUnits.fold(0, (prev, c) => prev + c);
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final name = supplier.name ?? '';
    final initials = _initials(name);
    final avatarColor = _avatarColor(name);
    final bottomPad = MediaQuery.of(context).padding.bottom;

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

          // Supplier info card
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
                    color: avatarColor.withValues(
                      alpha: tc.isDark ? 0.25 : 0.14,
                    ),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: avatarColor,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: AppText.rowTitle.copyWith(color: tc.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        supplier.companyName ?? '',
                        style: AppText.meta.copyWith(color: tc.ink3),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
                  icon: Icons.remove_red_eye_outlined,
                  label: t.viewDetails,
                  iconColor: tc.ink2,
                  textColor: tc.ink,
                  onTap: onViewDetails,
                ),
                Divider(color: tc.line2, height: 1, thickness: 1, indent: 52),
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

          // Cancel button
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

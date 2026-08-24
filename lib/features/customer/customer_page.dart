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
import 'create_customer.dart';
import 'customer_detail_page.dart';
import 'customer_model.dart';
import 'customer_provider.dart';
import 'update_customer.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  CustomerProvider? _provider;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _provider = context.read<CustomerProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadCustomers(isRefresh: true);
      if (mounted) _provider!.startSyncListener();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _provider!.loadCustomers();
    }
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _provider!.loadCustomers(isRefresh: true, search: value);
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
              _CustomerHeader(onAddNew: _openCreate),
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
                    const SizedBox(height: 12),
                    Consumer<CustomerProvider>(
                      builder: (_, prov, _) => _FilterChipsRow(
                        current: prov.groupFilter,
                        total: prov.totalCount,
                        onChanged: prov.setFilter,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              Expanded(
                child: Consumer<CustomerProvider>(
                  builder: (_, prov, _) {
                    if (prov.isLoading && prov.customers.isEmpty) {
                      return const Center(child: CustomLoader());
                    }

                    if (prov.customers.isEmpty) {
                      return NoDataFoundWidget(
                        svgAssetPath: 'assets/images/Nofilefound.svg',
                        message: t.noDataFound,
                        messageTextStyle: AppText.body.copyWith(color: tc.ink3),
                      );
                    }

                    return RefreshIndicator(
                      color: tc.accent,
                      onRefresh: () => prov.loadCustomers(isRefresh: true),
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            ...List.generate(prov.customers.length, (index) {
                              final c = prov.customers[index];
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 12,
                                  left: AppSpacing.gutter,
                                  right: AppSpacing.gutter,
                                ),
                                child: _CustomerCard(
                                  customer: c,
                                  onTap: () => _showOptionsSheet(c),
                                  onViewDetails: () => _openDetail(c),
                                  onEdit: () => _openUpdate(c),
                                  onDelete: () => _confirmDelete(c),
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

  void _showOptionsSheet(CustomerEntity c) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _CustomerOptionsSheet(
        customer: c,
        onViewDetails: () {
          Navigator.pop(context);
          _openDetail(c);
        },
        onEdit: () {
          Navigator.pop(context);
          _openUpdate(c);
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(c);
        },
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openDetail(CustomerEntity c) {
    FocusManager.instance.primaryFocus?.unfocus();

    final provider = context.read<CustomerProvider>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: provider,
          child: CustomerDetailPage(customer: c),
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
    final provider = context.read<CustomerProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: const CreateCustomerSheet(),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _openUpdate(CustomerEntity c) {
    FocusManager.instance.primaryFocus?.unfocus();

    final tc = ThemeColor.instance..update(context);
    final provider = context.read<CustomerProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateCustomerSheet(customer: c),
      ),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  void _confirmDelete(CustomerEntity c) {
    FocusManager.instance.primaryFocus?.unfocus();

    final t = AppLocalizations.of(context)!;

    showConfirmationDialog(
      context: context,
      title: t.delete,
      description: t.areYouSureYouWantToExecuteThisAction,
      confirmText: t.delete,
      iconPath: 'assets/icons/trash.svg',
      isSvg: true,
      onConfirm: () async => context.read<CustomerProvider>().deleteCustomer(c),
    ).then((_) {
      if (mounted) {
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _CustomerHeader extends StatelessWidget {
  final VoidCallback onAddNew;

  const _CustomerHeader({required this.onAddNew});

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
          Expanded(
            child: Text(
              t.customers,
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
                    style: TextStyle(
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

    final labels = ['${t.all} $formattedTotal', t.vip, t.retail, t.wholesale];
    final values = ['all', 'vip', 'retail', 'wholesale'];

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

// ─── Customer card ────────────────────────────────────────────────────────────

class _CustomerCard extends StatelessWidget {
  final CustomerEntity customer;
  final VoidCallback onTap;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomerCard({
    required this.customer,
    required this.onTap,
    required this.onViewDetails,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final name = customer.name ?? '';
    final initials = _initials(name);
    final avatarColor = _avatarColor(name);
    final creditLimit = double.tryParse(customer.creditLimit ?? '0') ?? 0;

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
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: tc.isDark ? 0.25 : 0.12),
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
            // Name + phone + group badge
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: AppText.rowTitle.copyWith(color: tc.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if ((customer.group ?? '').isNotEmpty) ...[
                        const SizedBox(width: 6),
                        _GroupBadge(group: customer.group!),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    customer.phone ?? '—',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: tc.ink3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Credit limit + 3-dot
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatLimit(creditLimit),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: tc.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t.limit,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: tc.ink3,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),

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

  String _formatLimit(double v) {
    final abs = v.abs();
    return abs == abs.truncateToDouble()
        ? '${abs.toInt()}.00'
        : abs.toStringAsFixed(2);
  }
}

// ─── Group badge ──────────────────────────────────────────────────────────────

class _GroupBadge extends StatelessWidget {
  final String group;

  const _GroupBadge({required this.group});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final lower = group.toLowerCase();

    final Color inkColor;
    if (lower == 'vip') {
      inkColor = tc.vipInk;
    } else if (lower == 'wholesale') {
      inkColor = tc.wsInk;
    } else {
      inkColor = tc.retailInk;
    }

    final label = lower == 'vip'
        ? 'Vip'
        : lower == 'wholesale'
        ? 'Wholesale'
        : 'Retail';

    return Container(
      height: 19,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: inkColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: inkColor.withValues(alpha: 0.40), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
      ),
    );
  }
}

// ─── Options action sheet ─────────────────────────────────────────────────────

class _CustomerOptionsSheet extends StatelessWidget {
  final CustomerEntity customer;
  final VoidCallback onViewDetails;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomerOptionsSheet({
    required this.customer,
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
    final name = customer.name ?? '';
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

          // Customer info card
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
                      alpha: tc.isDark ? 0.25 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(12),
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
                        customer.phone ?? '',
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

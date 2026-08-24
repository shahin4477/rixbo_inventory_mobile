import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/confirmation_modal.dart';
import 'damage_wastage_detail_page.dart';
import 'damage_wastage_form_page.dart';
import 'damage_wastage_model.dart';
import 'damage_wastage_provider.dart';

class DamageWastagePage extends StatefulWidget {
  const DamageWastagePage({super.key});

  @override
  State<DamageWastagePage> createState() => _DamageWastagePageState();
}

class _DamageWastagePageState extends State<DamageWastagePage> {
  final _searchCtrl = TextEditingController();
  DamageWastageProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<DamageWastageProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadRecords(isRefresh: true);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDetail(DamageWastageEntity entity) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DamageWastageDetailPage(entity: entity)),
    ).then((_) => _provider!.loadRecords(isRefresh: true));
  }

  void _openForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DamageWastageFormPage()),
    ).then((_) => _provider!.loadRecords(isRefresh: true));
  }

  void _showOptionsSheet(DamageWastageEntity entity) {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _OptionsSheet(
        entity: entity,
        onViewDetail: () {
          Navigator.pop(context);
          _openDetail(entity);
        },
        onSubmit: () {
          Navigator.pop(context);
          _doSubmit(entity);
        },
        onApprove: () {
          Navigator.pop(context);
          _doApprove(entity);
        },
        onReject: () {
          Navigator.pop(context);
          _showRejectDialog(entity);
        },
        onDelete: () {
          Navigator.pop(context);
          _confirmDelete(entity);
        },
      ),
    );
  }

  void _confirmDelete(DamageWastageEntity entity) {
    final t = AppLocalizations.of(context)!;
    showConfirmationDialog(
      context: context,
      title: t.delete,
      description: t.areYouSureYouWantToExecuteThisAction,
      confirmText: t.delete,
      iconPath: 'assets/icons/trash.svg',
      isSvg: true,
      onConfirm: () async =>
          context.read<DamageWastageProvider>().deleteRecord(entity.id!),
    );
  }

  Future<void> _doSubmit(DamageWastageEntity entity) async {
    final confirmed = await _showConfirmDialog(
      title: 'Submit for approval?',
      message: 'This record will be sent to a manager for review.',
      confirmLabel: 'Submit',
      confirmColor: ThemeColor.instance.accent,
    );
    if (!confirmed) return;
    if (mounted) await context.read<DamageWastageProvider>().submitRecord(entity.id!);
  }

  Future<void> _doApprove(DamageWastageEntity entity) async {
    final confirmed = await _showConfirmDialog(
      title: 'Approve record?',
      message: 'Stock will be reduced for all items in this record.',
      confirmLabel: 'Approve',
      confirmColor: ThemeColor.instance.emInk,
    );
    if (!confirmed) return;
    if (mounted) await context.read<DamageWastageProvider>().approve(entity.id!);
  }

  Future<void> _showRejectDialog(DamageWastageEntity entity) async {
    final reason = await _showReasonDialog();
    if (reason == null) return;
    if (mounted) await context.read<DamageWastageProvider>().reject(entity.id!, reason: reason);
  }

  Future<bool> _showConfirmDialog({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
  }) async {
    final tc = ThemeColor.instance..update(context);
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tc.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title,
          style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700,
              fontSize: 17, color: tc.ink)),
        content: Text(message,
          style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: tc.ink2)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
              style: TextStyle(fontFamily: 'Inter', color: tc.ink2,
                  fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel,
              style: TextStyle(fontFamily: 'Inter', color: confirmColor,
                  fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<String?> _showReasonDialog() async {
    final tc = ThemeColor.instance..update(context);
    final ctrl = TextEditingController();
    return await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tc.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Reject record?',
          style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700,
              fontSize: 17, color: tc.ink)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('No stock changes will be made.',
              style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: tc.ink2)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              autofocus: true,
              maxLines: 3,
              style: TextStyle(fontFamily: 'Inter', fontSize: 14, color: tc.ink),
              decoration: InputDecoration(
                hintText: 'Reason for rejection…',
                hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 14, color: tc.ph),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
              style: TextStyle(fontFamily: 'Inter', color: tc.ink2,
                  fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () {
              final text = ctrl.text.trim();
              if (text.isEmpty) return;
              Navigator.pop(ctx, text);
            },
            child: Text('Reject',
              style: TextStyle(fontFamily: 'Inter', color: tc.redInk,
                  fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: tc.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DamageWastageHeader(onAddNew: _openForm),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter, 14, AppSpacing.gutter, 0),
              child: Column(
                children: [
                  _SearchBox(
                    tc: tc,
                    controller: _searchCtrl,
                    onChanged: (q) => _provider!.setSearch(q),
                  ),
                  const SizedBox(height: 12),
                  Consumer<DamageWastageProvider>(
                    builder: (_, provider, _) => _FilterChips(tc: tc, provider: provider),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Expanded(
              child: Consumer<DamageWastageProvider>(
                builder: (context, provider, _) {
                  final records = provider.records;
                  if (provider.isLoading && records.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (records.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning_amber_outlined, size: 48,
                              color: tc.ink3),
                          const SizedBox(height: 12),
                          Text('No records found',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                                color: tc.ink3)),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: tc.accent,
                    onRefresh: () => provider.loadRecords(isRefresh: true),
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                          AppSpacing.gutter, 4, AppSpacing.gutter, 20 + bottom),
                      itemCount: records.length,
                      itemBuilder: (ctx, i) {
                        final e = records[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _DamageCard(
                            entity: e,
                            onTap: () => _openDetail(e),
                            onOptions: () => _showOptionsSheet(e),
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
    );
  }
}

// ─── Header (purchases page style) ────────────────────────────────────────────

class _DamageWastageHeader extends StatelessWidget {
  final VoidCallback onAddNew;
  const _DamageWastageHeader({required this.onAddNew});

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
            child: SvgPicture.asset(
              'assets/icons/angle-left.svg',
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(tc.ink, BlendMode.srcIn),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              t.damageAndWastage,
              style: AppText.title.copyWith(color: tc.ink, fontSize: 22)),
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
                  Icon(Icons.add, color: Colors.white, size: 16),
                  SizedBox(width: 6),
                  Text(
                    t.addNew,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                        fontWeight: FontWeight.w600, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final ThemeColor tc;
  
  final TextEditingController controller;
  final void Function(String) onChanged;
  const _SearchBox({required this.tc, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: tc.fieldBg,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: tc.line),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      child: Row(
        children: [
          Icon(Icons.search, size: 18, color: tc.ph),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ink, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: t.search,
                hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ph, fontWeight: FontWeight.w400),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final ThemeColor tc;
  final DamageWastageProvider provider;
  const _FilterChips({required this.tc, required this.provider});

  @override
  Widget build(BuildContext context) {
    final labels = ['All', 'Draft', 'Pending', 'Approved', 'Rejected'];
    final counts = [
      provider.totalCount,
      provider.draftCount,
      provider.pendingCount,
      provider.approvedCount,
      provider.rejectedCount,
    ];
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final active = provider.statusFilter == i;
          return GestureDetector(
            onTap: () => provider.setFilter(i),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: active ? tc.ink : tc.surface,
                borderRadius: BorderRadius.circular(AppRadius.chip),
                border: active ? null : Border.all(color: tc.chipLine),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(labels[i],
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : tc.ink2,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('${counts[i]}',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: active ? Colors.white.withValues(alpha: 0.55) : tc.ph,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Damage Card ──────────────────────────────────────────────────────────────

class _DamageCard extends StatelessWidget {
  final DamageWastageEntity entity;
  final VoidCallback onTap;
  final VoidCallback onOptions;

  const _DamageCard({
    required this.entity,
    required this.onTap,
    required this.onOptions,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: tc.line),
          boxShadow: const [
            BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
            BoxShadow(color: Color(0x09101214), blurRadius: 22, offset: Offset(0, 8)),
          ],
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: reference + options
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entity.referenceNo ?? '—',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: tc.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(entity.formattedDate,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          color: tc.ink3,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onOptions,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tc.iconSq,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: tc.line),
                    ),
                    child: Icon(Icons.more_vert, size: 16, color: tc.ink3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            // Reason + Status badges
            Row(
              children: [
                _ReasonBadge(tc: tc, label: entity.reasonLabel),
                const SizedBox(width: 8),
                _StatusBadge(tc: tc, entity: entity),
              ],
            ),
            // Footer: total loss
            Container(
              margin: const EdgeInsets.only(top: 13),
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: tc.line2))),
              child: Row(
                children: [
                  Text('Total loss',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 12.5, color: tc.ink3)),
                  const Spacer(),
                  Text(entity.formattedTotalAmount,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: tc.redInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReasonBadge extends StatelessWidget {
  final ThemeColor tc;
  final String label;
  const _ReasonBadge({required this.tc, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 21,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: tc.iconSq,
        borderRadius: BorderRadius.circular(99),
      ),
      alignment: Alignment.center,
      child: Text(label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tc.ink2,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ThemeColor tc;
  final DamageWastageEntity entity;
  const _StatusBadge({required this.tc, required this.entity});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color ink;
    if (entity.isDraft) {
      bg = tc.iconSq;
      ink = tc.ink2;
    } else if (entity.isPending) {
      bg = tc.amberBg;
      ink = tc.amberInk;
    } else if (entity.isApproved) {
      bg = tc.emBg;
      ink = tc.emInk;
    } else {
      bg = tc.redInk.withValues(alpha: 0.10);
      ink = tc.redInk;
    }

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      alignment: Alignment.center,
      child: Text(entity.statusLabel,
        style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, fontWeight: FontWeight.w700, color: ink),
      ),
    );
  }
}

// ─── Options Sheet ────────────────────────────────────────────────────────────

class _OptionsSheet extends StatelessWidget {
  final DamageWastageEntity entity;
  final VoidCallback onViewDetail;
  final VoidCallback? onSubmit;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onDelete;

  const _OptionsSheet({
    required this.entity,
    required this.onViewDetail,
    this.onSubmit,
    this.onApprove,
    this.onReject,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final isDraft = entity.isDraft;
    final isPending = entity.isPending;

    final Color badgeBg;
    final Color badgeInk;
    final IconData badgeIcon;
    if (isDraft) {
      badgeBg = tc.iconSq;
      badgeInk = tc.ink2;
      badgeIcon = Icons.edit_note;
    } else if (isPending) {
      badgeBg = tc.amberBg;
      badgeInk = tc.amberInk;
      badgeIcon = Icons.circle;
    } else if (entity.isApproved) {
      badgeBg = tc.emBg;
      badgeInk = tc.emInk;
      badgeIcon = Icons.check;
    } else {
      badgeBg = tc.redInk.withValues(alpha: 0.10);
      badgeInk = tc.redInk;
      badgeIcon = Icons.close;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Mini info card
            Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Color(0x24101214), blurRadius: 30, offset: Offset(0, 8))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(11)),
                    child: Icon(badgeIcon, size: isPending ? 8 : 16, color: badgeInk),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entity.referenceNo ?? '—',
                          style: TextStyle(fontFamily: 'monospace', fontSize: 15,
                              fontWeight: FontWeight.w600, color: tc.ink)),
                        const SizedBox(height: 2),
                        Text('${entity.reasonLabel} · ${entity.statusLabel}',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: tc.ink3)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Actions list
            Container(
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Color(0x24101214), blurRadius: 30, offset: Offset(0, 8))],
              ),
              child: Column(
                children: [
                  _ActionRow(
                    tc: tc,
                    icon: Icons.visibility_outlined,
                    label: 'View Details',
                    onTap: onViewDetail,
                    hasDivider: isDraft || isPending,
                  ),
                  if (isDraft) ...[
                    _ActionRow(
                      tc: tc,
                      icon: Icons.send_outlined,
                      label: 'Submit for Approval',
                      labelColor: tc.accent,
                      iconColor: tc.accent,
                      onTap: onSubmit,
                      hasDivider: true,
                    ),
                    _ActionRow(
                      tc: tc,
                      icon: Icons.delete_outline_rounded,
                      label: 'Delete',
                      labelColor: tc.redInk,
                      iconColor: tc.redInk,
                      onTap: onDelete,
                      hasDivider: false,
                    ),
                  ],
                  if (isPending) ...[
                    _ActionRow(
                      tc: tc,
                      icon: Icons.check,
                      label: 'Approve',
                      labelColor: tc.emInk,
                      iconColor: tc.emInk,
                      onTap: onApprove,
                      hasDivider: true,
                    ),
                    _ActionRow(
                      tc: tc,
                      icon: Icons.close,
                      label: 'Reject',
                      labelColor: tc.redInk,
                      iconColor: tc.redInk,
                      onTap: onReject,
                      hasDivider: false,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 9),
            // Cancel
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  color: tc.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Color(0x24101214), blurRadius: 30, offset: Offset(0, 8))],
                ),
                alignment: Alignment.center,
                child: Text('Cancel',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                      fontWeight: FontWeight.w700, color: tc.ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final ThemeColor tc;
  final IconData icon;
  final String label;
  final Color? labelColor;
  final Color? iconColor;
  final VoidCallback? onTap;
  final bool hasDivider;

  const _ActionRow({
    required this.tc,
    required this.icon,
    required this.label,
    this.labelColor,
    this.iconColor,
    required this.onTap,
    required this.hasDivider,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          border: hasDivider
              ? Border(bottom: BorderSide(color: tc.line2))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: iconColor ?? tc.ink2),
            const SizedBox(width: 13),
            Text(label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: labelColor ?? tc.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

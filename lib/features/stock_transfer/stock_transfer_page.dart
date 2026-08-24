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

import 'new_transfer_page.dart';
import 'stock_transfer_model.dart';
import 'stock_transfer_provider.dart';
import 'transfer_detail_page.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class StockTransferPage extends StatefulWidget {
  final bool showBackButton;

  const StockTransferPage({super.key, this.showBackButton = false});
  @override
  State<StockTransferPage> createState() => _StockTransferPageState();
}

class _StockTransferPageState extends State<StockTransferPage> {
  StockTransferProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<StockTransferProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider!.loadTransfers(isRefresh: true);
    });
  }

  void _showOptionsSheet(StockTransferEntity t) {
    FocusManager.instance.primaryFocus?.unfocus();
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _TransferOptionsSheet(
        transfer: t,
        onViewDetail: () {
          Navigator.pop(context);
          _openDetail(t);
        },
        onReceive: () {
          Navigator.pop(context);
          _openReceive(t);
        },
        onEdit: () {
          Navigator.pop(context);
          _openEdit(t);
        },
        onCancel: () {
          Navigator.pop(context);
          _confirmCancel(t);
        },
      ),
    );
  }

  void _openDetail(StockTransferEntity t) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransferDetailPage(transfer: t),
      ),
    );
  }

  void _openReceive(StockTransferEntity t) {
    if (t.id == null) return;
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      isScrollControlled: true,
      builder: (_) => _ReceiveSheet(transfer: t),
    );
  }

  void _openEdit(StockTransferEntity t) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewTransferPage(
          editId: t.id,
          preFromBranchId: t.fromBranchId,
          preFromBranchName: t.fromBranchName,
          preToBranchId: t.toBranchId,
          preToBranchName: t.toBranchName,
          preDate: t.transferDate,
          preNotes: t.notes,
        ),
      ),
    );
  }

  Future<void> _confirmCancel(StockTransferEntity t) async {
    final tc = ThemeColor.instance..update(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tc.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        title: Text(
          'Cancel Transfer',
          style: AppText.rowTitle.copyWith(color: tc.ink),
        ),
        content: Text(
          'Are you sure you want to cancel ${t.referenceNo ?? 'this transfer'}?',
          style: AppText.body.copyWith(
            color: tc.ink2,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Keep',
              style: TextStyle(color: tc.ink2),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Cancel transfer',
              style: TextStyle(color: tc.redInk),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && t.id != null && mounted) {
      context.read<StockTransferProvider>().cancelTransfer(t.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    final headerH = top + 130.0;

    return Consumer<StockTransferProvider>(
      builder: (context, provider, _) {
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Scaffold(
            backgroundColor: tc.bg,
            body: Stack(
              children: [
                // ── Scrollable content ──────────────────────────────────────
                CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(child: SizedBox(height: headerH)),

                    // KPI strip
                    SliverToBoxAdapter(
                      child: _KpiStrip(
                        tc: tc,
                        inTransitCount: provider.inTransitCount,
                        receivedCount: provider.receivedCount,
                        cancelledCount: provider.cancelledCount,
                      ),
                    ),

                    // Filter chips
                    SliverToBoxAdapter(
                      child: _FilterRow(
                        active: provider.statusFilter,
                        tc: tc,
                        totalCount: provider.transfers.length,
                        inTransitCount: provider.inTransitCount,
                        receivedCount: provider.receivedCount,
                        cancelledCount: provider.cancelledCount,
                        onTap: provider.setFilter,
                      ),
                    ),

                    // Section header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          12,
                          AppSpacing.gutter,
                          8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'ACTIVE TRANSFERS',
                              style: AppText.label.copyWith(color: tc.ink3),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Recent',
                                  style: AppText.meta.copyWith(
                                    color: tc.ink2,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 16,
                                  color: tc.ink2,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Loading or transfer list
                    if (provider.isLoading && provider.transfers.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: tc.accent,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.gutter,
                          0,
                          AppSpacing.gutter,
                          20 + bottom,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (ctx, i) {
                              final t = provider.transfers[i];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _TransferCard(
                                  t: t,
                                  onTap: () => _showOptionsSheet(t),
                                ),
                              );
                            },
                            childCount: provider.transfers.length,
                          ),
                        ),
                      ),
                  ],
                ),

                // ── Sticky blur header ───────────────────────────────────────
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        decoration: BoxDecoration(color: tc.bg),
                        padding: const EdgeInsets.only(top: 34),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TransferHeader(
                              showBackButton: widget.showBackButton,
                              onAddNew: () => _openCreate(context),
                            ),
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
                                  ),
                                  const SizedBox(height: 16),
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

// ─── KPI Strip ───────────────────────────────────────────────────────────────

class _KpiStrip extends StatelessWidget {
  final ThemeColor tc;
  final int inTransitCount;
  final int receivedCount;
  final int cancelledCount;

  const _KpiStrip({
    required this.tc,
    required this.inTransitCount,
    required this.receivedCount,
    required this.cancelledCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        16,
        AppSpacing.gutter,
        4,
      ),
      child: Row(
        children: [
          Expanded(
            child: _KpiTile(
              dot: tc.amberDot,
              label: 'In transit',
              value: '$inTransitCount',
              tc: tc,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiTile(
              dot: tc.emDot,
              label: 'Received',
              value: '$receivedCount',
              tc: tc,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _KpiTile(
              dot: tc.redInk,
              label: 'Cancelled',
              value: '$cancelledCount',
              tc: tc,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final Color dot;
  final String label, value;
  final ThemeColor tc;

  const _KpiTile({
    required this.dot,
    required this.label,
    required this.value,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 13),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tc.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: tc.ink3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.7,
              height: 1,
              color: tc.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter chips ─────────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final int active;
  final ThemeColor tc;
  final int totalCount;
  final int inTransitCount;
  final int receivedCount;
  final int cancelledCount;
  final ValueChanged<int> onTap;

  const _FilterRow({
    required this.active,
    required this.tc,
    required this.totalCount,
    required this.inTransitCount,
    required this.receivedCount,
    required this.cancelledCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chips = [
      ('All', totalCount),
      ('Transit', inTransitCount),
      ('Receive', receivedCount),
      ('Cancel', cancelledCount),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        14,
        AppSpacing.gutter,
        6,
      ),
      child: Row(
        children: chips.asMap().entries.map((e) {
          final i = e.key;
          final label = e.value.$1;
          final count = e.value.$2;
          final isActive = active == i;

          return Padding(
            padding: EdgeInsets.only(right: i < chips.length - 1 ? 8 : 0),
            child: GestureDetector(
              onTap: () => onTap(i),
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isActive ? tc.ink : tc.surface,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  border: isActive ? null : Border.all(color: tc.chipLine),
                ),
                child: Row(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isActive ? Colors.white : tc.ink2,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isActive
                            ? Colors.white.withValues(alpha: 0.55)
                            : tc.ph,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Transfer card ────────────────────────────────────────────────────────────

class _TransferCard extends StatelessWidget {
  final StockTransferEntity t;
  final VoidCallback? onTap;

  const _TransferCard({required this.t, this.onTap});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final isInTransit = t.status == 'in_transit';
    final isCancelled = t.status == 'cancelled';
    final timeColor = isInTransit
        ? tc.amberInk
        : isCancelled
            ? tc.redInk
            : tc.emInk;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: tc.line),          
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ID + status pill
            Row(
              children: [
                Text(
                  t.referenceNo ?? '—',
                  style: AppText.mono.copyWith(
                    color: tc.ink2,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                _StatusPill(status: t.status ?? ''),
              ],
            ),

            const SizedBox(height: 6),

            // Route row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   'From',
                      //   style: AppText.rowTitle.copyWith(color: tc.ink),
                      // ),
                      Text(
                        t.fromBranchName ?? '—',
                        style: AppText.rowTitle.copyWith(color: tc.ink),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CustomPaint(
                  size: const Size(28, 12),
                  painter: _DashedArrowPainter(color: tc.ink3),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Text(
                      //   'To',
                      //   style: AppText.rowTitle.copyWith(color: tc.ink2),
                      // ),
                      Text(
                        t.toBranchName ?? '—',
                        style: AppText.rowTitle.copyWith(color: tc.ink),
                        textAlign: TextAlign.end,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Footer
            Container(
              padding: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tc.line2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (isInTransit) ...[
                        Icon(
                          Icons.access_time_rounded,
                          size: 12,
                          color: timeColor,
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        t.transferDate ?? '—',
                        style: AppText.meta.copyWith(
                          color: timeColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

// ─── Status pill ──────────────────────────────────────────────────────────────

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    if (status == 'in_transit') {
      return Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tc.amberBg,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: tc.amberDot,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'In transit',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: tc.amberInk,
              ),
            ),
          ],
        ),
      );
    } else if (status == 'cancelled') {
      return Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tc.redInk.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cancel_rounded, size: 11, color: tc.redInk),
            const SizedBox(width: 6),
            Text(
              'Cancelled',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: tc.redInk,
              ),
            ),
          ],
        ),
      );
    } else {
      return Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: tc.emBg,
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check, size: 11, color: tc.emInk),
            const SizedBox(width: 6),
            Text(
              'Received',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: tc.emInk,
              ),
            ),
          ],
        ),
      );
    }
  }
}

// ─── Dashed arrow ─────────────────────────────────────────────────────────────

class _DashedArrowPainter extends CustomPainter {
  final Color color;
  const _DashedArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const dash = 2.0;
    const gap = 3.0;
    final arrowStart = size.width - 8;
    double x = 0;
    final cy = size.height / 2;
    while (x + dash < arrowStart) {
      canvas.drawLine(Offset(x, cy), Offset(x + dash, cy), paint);
      x += dash + gap;
    }

    final path = Path()
      ..moveTo(size.width - 7, 1)
      ..lineTo(size.width, cy)
      ..lineTo(size.width - 7, size.height - 1);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_DashedArrowPainter old) => old.color != color;
}

// ─── Options action sheet ─────────────────────────────────────────────────────

class _TransferOptionsSheet extends StatelessWidget {
  final StockTransferEntity transfer;
  final VoidCallback onViewDetail;
  final VoidCallback onReceive;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const _TransferOptionsSheet({
    required this.transfer,
    required this.onViewDetail,
    required this.onReceive,
    required this.onEdit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final isInTransit = transfer.status == 'in_transit';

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

          // Transfer info card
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
                    color: tc.accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.swap_horiz_rounded,
                    color: Color(0xFF2B50E0),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transfer.referenceNo ?? '—',
                        style: AppText.mono.copyWith(
                          color: tc.ink,
                          fontSize: 14,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${transfer.fromBranchName ?? '—'} → ${transfer.toBranchName ?? '—'}',
                        style: AppText.meta.copyWith(color: tc.ink3),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _StatusPill(status: transfer.status ?? ''),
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
                _SheetAction(
                  icon: Icons.remove_red_eye_outlined,
                  label: 'View details',
                  iconColor: tc.ink2,
                  textColor: tc.ink,
                  onTap: onViewDetail,
                ),
                if (isInTransit) ...[
                  Divider(
                    color: tc.line2,
                    height: 1,
                    thickness: 1,
                    indent: 52,
                  ),
                  _SheetAction(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Mark as received',
                    iconColor: tc.emInk,
                    textColor: tc.ink,
                    onTap: onReceive,
                  ),
                  Divider(
                    color: tc.line2,
                    height: 1,
                    thickness: 1,
                    indent: 52,
                  ),
                  // _SheetAction(
                  //   icon: Icons.edit_outlined,
                  //   label: 'Edit transfer',
                  //   iconColor: tc.ink2,
                  //   textColor: tc.ink,
                  //   onTap: onEdit,
                  // ),
                  // Divider(
                  //   color: tc.line2,
                  //   height: 1,
                  //   thickness: 1,
                  //   indent: 52,
                  // ),
                  _SheetAction(
                    icon: Icons.cancel_outlined,
                    label: 'Cancel transfer',
                    iconColor: tc.redInk,
                    textColor: tc.redInk,
                    onTap: onCancel,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Dismiss button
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
                'Cancel',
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

class _SheetAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback onTap;

  const _SheetAction({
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
            Icon(Icons.chevron_right, color: iconColor.withValues(alpha: 0.4), size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Receive sheet ────────────────────────────────────────────────────────────

class _ReceiveSheet extends StatefulWidget {
  final StockTransferEntity transfer;

  const _ReceiveSheet({required this.transfer});

  @override
  State<_ReceiveSheet> createState() => _ReceiveSheetState();
}

class _ReceiveSheetState extends State<_ReceiveSheet> {
  List<_ReceiveItem> _items = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    final detail = await context
        .read<StockTransferProvider>()
        .fetchDetail(widget.transfer.id!);

    if (!mounted) return;

    if (detail != null) {
      final rawItems = detail['items'] as List? ?? [];
      setState(() {
        _items = rawItems.map((e) {
          final map = e as Map<String, dynamic>;
          final product = map['product'] as Map<String, dynamic>?;
          final qty = (map['quantity'] as num?)?.toInt() ?? 0;
          return _ReceiveItem(
            transferItemId: map['id'] as int,
            productName: product?['name'] as String? ?? '—',
            quantity: qty,
            receivedQty: qty,
          );
        }).toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final items = _items
        .map((i) => {
              'transfer_item_id': i.transferItemId,
              'received_quantity': i.receivedQty,
            })
        .toList();

    final ok = await context.read<StockTransferProvider>().receiveTransfer(
          widget.transfer.id!,
          items,
          notes: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.bg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 0),
            child: Container(
              width: 38,
              height: 5,
              decoration: BoxDecoration(
                color: tc.isDark
                    ? const Color(0x33FFFFFF)
                    : const Color(0x22000000),
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              14,
              AppSpacing.gutter,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Confirm Receipt',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: tc.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.transfer.referenceNo ?? '—',
                        style: AppText.mono.copyWith(
                          color: tc.ink3,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, color: tc.ink3, size: 20),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Divider(color: tc.line, height: 1),

          // Content
          Flexible(
            child: _isLoading
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: CircularProgressIndicator(
                        color: tc.accent,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : _items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'No items found for this transfer.',
                        style: AppText.meta.copyWith(color: tc.ink3),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      16,
                      AppSpacing.gutter,
                      8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ITEMS',
                          style: AppText.label.copyWith(color: tc.ph),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: tc.surface,
                            border: Border.all(color: tc.line),
                            borderRadius:
                                BorderRadius.circular(AppRadius.tile),
                          ),
                          child: Column(
                            children: [
                              for (int i = 0; i < _items.length; i++) ...[
                                _ReceiveItemRow(
                                  tc: tc,
                                  item: _items[i],
                                  onChanged: (v) => setState(
                                    () => _items[i].receivedQty = v,
                                  ),
                                ),
                                if (i < _items.length - 1)
                                  Divider(
                                    color: tc.line2,
                                    height: 1,
                                    indent: AppSpacing.s16,
                                  ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'NOTES',
                          style: AppText.label.copyWith(color: tc.ph),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: tc.fieldBg,
                            border: Border.all(color: tc.line),
                            borderRadius:
                                BorderRadius.circular(AppRadius.field),
                          ),
                          child: TextField(
                            controller: _noteCtrl,
                            minLines: 2,
                            maxLines: 4,
                            style: AppText.body.copyWith(color: tc.ink),
                            decoration: InputDecoration(
                              hintText: 'Notes (optional)',
                              hintStyle:
                                  AppText.body.copyWith(color: tc.ph),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.all(AppSpacing.s14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // Footer
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.s14,
              AppSpacing.gutter,
              bottom + AppSpacing.s20,
            ),
            decoration: BoxDecoration(
              color: tc.bg,
              border: Border(top: BorderSide(color: tc.line)),
            ),
            child: GestureDetector(
              onTap:
                  (_isLoading || _isSubmitting || _items.isEmpty)
                      ? null
                      : _submit,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: (_isLoading || _isSubmitting || _items.isEmpty)
                      ? tc.disabledBg
                      : tc.emInk,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  boxShadow: (_isLoading || _isSubmitting || _items.isEmpty)
                      ? null
                      : [
                          BoxShadow(
                            color: tc.emInk.withValues(alpha: 0.30),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                ),
                alignment: Alignment.center,
                child: Text(
                  _isSubmitting ? 'Confirming…' : 'Confirm receipt',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: (_isLoading || _isSubmitting || _items.isEmpty)
                        ? tc.disabledInk
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiveItem {
  final int transferItemId;
  final String productName;
  final int quantity;
  int receivedQty;

  _ReceiveItem({
    required this.transferItemId,
    required this.productName,
    required this.quantity,
    required this.receivedQty,
  });
}

class _ReceiveItemRow extends StatelessWidget {
  final ThemeColor tc;
  final _ReceiveItem item;
  final ValueChanged<int> onChanged;

  const _ReceiveItemRow({
    required this.tc,
    required this.item,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: AppText.body.copyWith(color: tc.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Qty sent: ${item.quantity}',
                  style: AppText.meta.copyWith(color: tc.ink3),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          // Received qty controls
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _QtyCircleBtn(
                icon: Icons.remove,
                onTap: item.receivedQty > 0
                    ? () => onChanged(item.receivedQty - 1)
                    : null,
                tc: tc,
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${item.receivedQty}',
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    color: tc.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              _QtyCircleBtn(
                icon: Icons.add,
                onTap: item.receivedQty < item.quantity
                    ? () => onChanged(item.receivedQty + 1)
                    : null,
                tc: tc,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final ThemeColor tc;

  const _QtyCircleBtn({
    required this.icon,
    required this.onTap,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? tc.iconSq : tc.disabledBg,
        ),
        child: Icon(
          icon,
          size: 15,
          color: enabled ? tc.ink : tc.disabledInk,
        ),
      ),
    );
  }
}

// ─── Page header ──────────────────────────────────────────────────────────────

void _openCreate(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const NewTransferPage()),
  );
}

class _TransferHeader extends StatelessWidget {
  final bool showBackButton;
  final VoidCallback onAddNew;

  const _TransferHeader({required this.showBackButton, required this.onAddNew});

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
          if (showBackButton) ...[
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
              t.transfers,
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

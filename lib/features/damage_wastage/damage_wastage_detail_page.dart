import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import 'damage_wastage_model.dart';
import 'damage_wastage_provider.dart';

class DamageWastageDetailPage extends StatefulWidget {
  final DamageWastageEntity entity;

  const DamageWastageDetailPage({super.key, required this.entity});

  @override
  State<DamageWastageDetailPage> createState() =>
      _DamageWastageDetailPageState();
}

class _DamageWastageDetailPageState extends State<DamageWastageDetailPage> {
  Map<String, dynamic>? _detail;
  bool _loading = true;
  String? _error;

  // local copy so we can update status without leaving the page
  late DamageWastageEntity _entity;

  final _fmt = NumberFormat('#,##0.00');

  @override
  void initState() {
    super.initState();
    _entity = widget.entity;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    if (_entity.id == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() { _loading = true; _error = null; });
    final detail = await context.read<DamageWastageProvider>()
        .fetchDetail(_entity.id!);
    if (!mounted) return;
    if (detail != null) {
      setState(() { _detail = detail; _loading = false; });
    } else {
      setState(() { _loading = false; _error = 'Could not load record details'; });
    }
  }

  List<DwDetailItem> get _items {
    if (_detail == null) return [];
    final raw = _detail!['items'] as List? ?? [];
    return raw.map((e) => DwDetailItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  String? get _detailNotes => _detail?['notes'] as String?;
  String? get _approvedByName {
    final v = _detail?['approver'];
    if (v is Map) return v['name'] as String?;
    return _entity.approvedBy;
  }

  Future<void> _doSubmit() async {
    final confirmed = await _showConfirm(
      title: 'Submit for approval?',
      message: 'This record will be sent to a manager for review.',
      confirmLabel: 'Submit',
      confirmColor: ThemeColor.instance.accent,
    );
    if (!confirmed || !mounted) return;
    final ok = await context.read<DamageWastageProvider>().submitRecord(_entity.id!);
    if (ok && mounted) {
      setState(() => _entity.status = 'pending_approval');
      await _loadDetail();
    }
  }

  Future<void> _doApprove() async {
    final confirmed = await _showConfirm(
      title: 'Approve record?',
      message: 'Stock will be reduced for all items in this record.',
      confirmLabel: 'Approve',
      confirmColor: ThemeColor.instance.emInk,
    );
    if (!confirmed || !mounted) return;
    final ok = await context.read<DamageWastageProvider>().approve(_entity.id!);
    if (ok && mounted) {
      setState(() => _entity.status = 'approved');
      await _loadDetail();
    }
  }

  Future<void> _doReject() async {
    final reason = await _showReasonDialog();
    if (reason == null || !mounted) return;
    final ok = await context.read<DamageWastageProvider>().reject(_entity.id!, reason: reason);
    if (ok && mounted) {
      setState(() => _entity.status = 'rejected');
      await _loadDetail();
    }
  }

  Future<bool> _showConfirm({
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

    return Scaffold(
      backgroundColor: tc.bg,
      body: Column(
        children: [
          _buildHeader(tc),
          Expanded(child: _buildBody(tc)),
          if (_entity.isDraft) _buildSubmitBar(tc),
          if (_entity.isPending) _buildApproveRejectBar(tc),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeColor tc) {
    Widget? trailingIcon;
    if (_entity.isApproved) {
      trailingIcon = Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: tc.emInk,
          borderRadius: BorderRadius.circular(11),
          boxShadow: const [BoxShadow(color: Color(0x24101214), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: const Icon(Icons.check, color: Colors.white, size: 16),
      );
    } else if (_entity.isRejected) {
      trailingIcon = Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: tc.redInk,
          borderRadius: BorderRadius.circular(11),
          boxShadow: const [BoxShadow(color: Color(0x24101214), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: const Icon(Icons.close, color: Colors.white, size: 16),
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          color: tc.blurHeaderBg,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: tc.surface,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: tc.chipLine),
                        boxShadow: const [BoxShadow(color: Color(0x0D101214), blurRadius: 2, offset: Offset(0, 1))],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.chevron_left, size: 18, color: tc.ink),
                          const SizedBox(width: 2),
                          Text(_entity.referenceNo ?? '—',
                            style: TextStyle(fontFamily: 'monospace', fontSize: 13.5,
                                fontWeight: FontWeight.w600, color: tc.ink)),
                        ],
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const Spacer(),
                    trailingIcon,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ThemeColor tc) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 40, color: tc.ink3),
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(fontFamily: 'Inter', color: tc.ink3)),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _loadDetail,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: tc.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Retry',
                  style: TextStyle(fontFamily: 'Inter', color: Colors.white,
                      fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      );
    }

    final items = _items;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 18, AppSpacing.gutter, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(_entity.referenceNo ?? '—',
            style: TextStyle(fontFamily: 'monospace', fontSize: 21,
                fontWeight: FontWeight.w700, letterSpacing: -0.5, color: tc.ink)),
          const SizedBox(height: 4),
          Text('${_entity.formattedDate} · ${_entity.reasonLabel}',
            style: TextStyle(fontFamily: 'Inter', fontSize: 13.5, color: tc.ink3)),
          const SizedBox(height: 10),
          _StatusBadge(tc: tc, entity: _entity),
          const SizedBox(height: 16),

          // Record Info card
          _InfoCard(tc: tc, rows: _buildInfoRows(tc)),

          // Damaged Items
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text('DAMAGED ITEMS',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                  fontWeight: FontWeight.w600, letterSpacing: 0.4, color: tc.ink3)),
          ),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ItemCard(tc: tc, item: item, fmt: _fmt),
          )),
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
              child: Row(
                children: [
                  Text('Total',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                        fontWeight: FontWeight.w700, color: tc.ink2)),
                  const Spacer(),
                  Text(_fmt.format(items.fold(0.0, (s, i) => s + i.total)),
                    style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                        fontWeight: FontWeight.w700, color: tc.redInk,
                        fontFeatures: const [FontFeature.tabularFigures()])),
                ],
              ),
            ),

          // Status banner
          const SizedBox(height: 16),
          _statusBanner(tc),

          // Notes
          if (_detailNotes?.isNotEmpty ?? false) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Text('NOTES',
                style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                    fontWeight: FontWeight.w600, letterSpacing: 0.4, color: tc.ink3)),
            ),
            Container(
              decoration: BoxDecoration(
                color: tc.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tc.line),
                boxShadow: const [BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1))],
              ),
              padding: const EdgeInsets.all(16),
              child: Text(_detailNotes!,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                    color: tc.ink2, height: 1.5)),
            ),
          ],

          if (_entity.isDraft || _entity.isPending) const SizedBox(height: 110),
        ],
      ),
    );
  }

  List<_InfoRow> _buildInfoRows(ThemeColor tc) {
    final rows = <_InfoRow>[];

    if (_entity.referenceNo != null) {
      rows.add(_InfoRow('Reference', _entity.referenceNo!, mono: true));
    }
    if (_entity.damageDate != null) {
      rows.add(_InfoRow('Date', _entity.formattedDate));
    }
    if (_entity.reason != null) {
      rows.add(_InfoRow('Reason', _entity.reasonLabel));
    }
    rows.add(_InfoRow('Total Loss', _entity.formattedTotalAmount,
        valueColor: tc.redInk, valueBold: true, mono: true));
    if (_entity.createdBy != null) {
      rows.add(_InfoRow('Created By', _entity.createdBy!));
    }
    if (_entity.isApproved) {
      if (_approvedByName != null) {
        rows.add(_InfoRow('Approved By', _approvedByName!));
      }
      if (_entity.formattedApprovedAt != null) {
        rows.add(_InfoRow('Approved At', _entity.formattedApprovedAt!));
      }
    }
    return rows;
  }

  Widget _statusBanner(ThemeColor tc) {
    if (_entity.isDraft) {
      return Container(
        decoration: BoxDecoration(
          color: tc.iconSq,
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.edit_note, size: 17, color: tc.ink2),
            const SizedBox(width: 9),
            Expanded(
              child: Text('This is a draft. Submit it for approval when ready.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                    fontWeight: FontWeight.w600, color: tc.ink2, height: 1.45)),
            ),
          ],
        ),
      );
    }
    if (_entity.isPending) {
      return Container(
        decoration: BoxDecoration(
          color: tc.amberBg,
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 17, color: tc.amberInk),
            const SizedBox(width: 9),
            Expanded(
              child: Text('Awaiting manager approval. Stock will be reduced upon approval.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                    fontWeight: FontWeight.w600, color: tc.amberInk, height: 1.45)),
            ),
          ],
        ),
      );
    }
    if (_entity.isApproved) {
      return Container(
        decoration: BoxDecoration(
          color: tc.emBg,
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            Icon(Icons.check, size: 17, color: tc.emInk),
            const SizedBox(width: 9),
            Expanded(
              child: Text('Stock has been reduced for all items in this record.',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                    fontWeight: FontWeight.w600, color: tc.emInk)),
            ),
          ],
        ),
      );
    }
    // rejected
    return Container(
      decoration: BoxDecoration(
        color: tc.redInk.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Icon(Icons.cancel_outlined, size: 17, color: tc.redInk),
          const SizedBox(width: 9),
          Expanded(
            child: Text('This record was rejected. No stock changes were made.',
              style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                  fontWeight: FontWeight.w600, color: tc.redInk)),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBar(ThemeColor tc) {
    return Consumer<DamageWastageProvider>(
      builder: (context, provider, child) {
        final loading = provider.isActioning;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tc.bg.withValues(alpha: 0), tc.bg, tc.bg],
              stops: const [0, 0.45, 1],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 14, AppSpacing.gutter, 30),
          child: GestureDetector(
            onTap: loading ? null : _doSubmit,
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: loading ? tc.disabledBg : tc.accent,
                borderRadius: BorderRadius.circular(AppRadius.button),
                boxShadow: loading ? null : const [
                  BoxShadow(color: Color(0x29101214), blurRadius: 24, offset: Offset(0, 10)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  else ...[
                    const Icon(Icons.send_outlined, color: Colors.white, size: 16),
                    const SizedBox(width: 9),
                    Text('Submit for Approval',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: loading ? tc.disabledInk : Colors.white)),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildApproveRejectBar(ThemeColor tc) {
    return Consumer<DamageWastageProvider>(
      builder: (context, provider, child) {
        final loading = provider.isActioning;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tc.bg.withValues(alpha: 0), tc.bg, tc.bg],
              stops: const [0, 0.45, 1],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 14, AppSpacing.gutter, 30),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: loading ? null : _doApprove,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: loading ? tc.disabledBg : tc.emInk,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: loading ? null : const [
                        BoxShadow(color: Color(0x28101214), blurRadius: 20, offset: Offset(0, 8)),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (loading)
                          const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        else ...[
                          const Icon(Icons.check, color: Colors.white, size: 15),
                          const SizedBox(width: 8),
                          const Text('Approve',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                                fontWeight: FontWeight.w600, color: Colors.white)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: loading ? null : _doReject,
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: tc.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: tc.redInk, width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.close, color: tc.redInk, size: 14),
                        const SizedBox(width: 8),
                        Text('Reject',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                              fontWeight: FontWeight.w600, color: tc.redInk)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Info card ────────────────────────────────────────────────────────────────

class _InfoRow {
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;
  final bool mono;

  const _InfoRow(this.label, this.value,
      {this.valueColor, this.valueBold = false, this.mono = false});
}

class _InfoCard extends StatelessWidget {
  final ThemeColor tc;
  final List<_InfoRow> rows;

  const _InfoCard({required this.tc, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tc.line),
        boxShadow: const [BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('RECORD INFO',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                  fontWeight: FontWeight.w600, letterSpacing: 0.4, color: tc.ink3)),
          ),
          ...rows.asMap().entries.map((entry) {
            final row = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: tc.line2)),
              ),
              child: Row(
                children: [
                  Text(row.label,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13.5, color: tc.ink3)),
                  const Spacer(),
                  Text(row.value,
                    style: TextStyle(
                      fontFamily: row.mono ? 'monospace' : 'Inter',
                      fontSize: row.valueBold ? 15 : 14,
                      fontWeight: row.valueBold ? FontWeight.w700 : FontWeight.w600,
                      color: row.valueColor ?? tc.ink,
                      fontFeatures: row.mono ? const [FontFeature.tabularFigures()] : null,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─── Item card ────────────────────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  final ThemeColor tc;
  final DwDetailItem item;
  final NumberFormat fmt;

  const _ItemCard({required this.tc, required this.item, required this.fmt});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tc.line),
        boxShadow: const [BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1))],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.productName,
                      style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                          fontWeight: FontWeight.w600, letterSpacing: -0.1, color: tc.ink)),
                    if (item.sku != null)
                      Text(item.sku!,
                        style: TextStyle(fontFamily: 'monospace', fontSize: 12,
                            color: tc.ink3)),
                  ],
                ),
              ),
              Text(fmt.format(item.total),
                style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                    fontWeight: FontWeight.w700, color: tc.redInk,
                    fontFeatures: const [FontFeature.tabularFigures()])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _stat(tc, 'QTY', '${item.quantity}')),
              Expanded(child: _stat(tc, 'UNIT COST', fmt.format(item.unitCost))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(ThemeColor tc, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
          style: TextStyle(fontFamily: 'Inter', fontSize: 10,
              color: tc.ink3, letterSpacing: 0.3)),
        const SizedBox(height: 3),
        Text(value,
          style: TextStyle(fontFamily: 'Inter', fontSize: 14,
              fontWeight: FontWeight.w700, color: tc.ink,
              fontFeatures: const [FontFeature.tabularFigures()])),
      ],
    );
  }
}

// ─── Status badge ─────────────────────────────────────────────────────────────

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
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      alignment: Alignment.center,
      child: Text(entity.statusLabel,
        style: TextStyle(fontFamily: 'Inter', fontSize: 12,
            fontWeight: FontWeight.w700, color: ink)),
    );
  }
}

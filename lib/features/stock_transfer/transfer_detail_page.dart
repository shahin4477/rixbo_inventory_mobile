import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import 'stock_transfer_model.dart';
import 'stock_transfer_provider.dart';

// ─── Local data classes ───────────────────────────────────────────────────────

class _DetailItem {
  final int transferItemId;
  final int productId;
  final String productName;
  final String? sku;
  final int quantity;
  final int? receivedQuantity;
  int receiveQty; // mutable for the receive sheet

  _DetailItem({
    required this.transferItemId,
    required this.productId,
    required this.productName,
    this.sku,
    required this.quantity,
    this.receivedQuantity,
    required this.receiveQty,
  });

  factory _DetailItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'] as Map<String, dynamic>?;
    final qty = (json['quantity'] as num?)?.toInt() ?? 0;
    return _DetailItem(
      transferItemId: json['id'] as int,
      productId: (product?['id'] as int?) ?? 0,
      productName: product?['name'] as String? ?? '—',
      sku: product?['sku'] as String?,
      quantity: qty,
      receivedQuantity: (json['received_quantity'] as num?)?.toInt(),
      receiveQty: qty,
    );
  }
}

class _TransferDetail {
  final int id;
  final String referenceNo;
  final String fromBranchName;
  final String toBranchName;
  final String transferDate;
  final String status;
  final String? notes;
  final String? createdAt;
  final String? createdByName;
  final String? receivedByName;
  final String? receivedAt;
  final List<_DetailItem> items;

  _TransferDetail({
    required this.id,
    required this.referenceNo,
    required this.fromBranchName,
    required this.toBranchName,
    required this.transferDate,
    required this.status,
    this.notes,
    this.createdAt,
    this.createdByName,
    this.receivedByName,
    this.receivedAt,
    required this.items,
  });

  bool get isInTransit => status == 'in_transit';
  bool get isCancelled => status == 'cancelled';

  factory _TransferDetail.fromJson(Map<String, dynamic> json) {
    final from = json['from_branch'] as Map<String, dynamic>?;
    final to = json['to_branch'] as Map<String, dynamic>?;
    final createdBy = json['created_by'] as Map<String, dynamic>?;
    final receivedBy = json['received_by'] as Map<String, dynamic>?;
    final rawItems = json['items'] as List? ?? [];
    return _TransferDetail(
      id: json['id'] as int,
      referenceNo: json['reference_no'] as String? ?? '—',
      fromBranchName: from?['name'] as String? ?? '—',
      toBranchName: to?['name'] as String? ?? '—',
      transferDate: json['transfer_date'] as String? ?? '—',
      status: json['status'] as String? ?? '',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String?,
      createdByName: createdBy?['name'] as String?,
      receivedByName: receivedBy?['name'] as String?,
      receivedAt: json['received_at'] as String?,
      items: rawItems
          .map((e) => _DetailItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ─── Page ────────────────────────────────────────────────────────────────────

class TransferDetailPage extends StatefulWidget {
  final StockTransferEntity transfer;

  const TransferDetailPage({super.key, required this.transfer});

  @override
  State<TransferDetailPage> createState() => _TransferDetailPageState();
}

class _TransferDetailPageState extends State<TransferDetailPage> {
  _TransferDetail? _detail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final raw = await context
        .read<StockTransferProvider>()
        .fetchDetail(widget.transfer.id!);

    if (!mounted) return;
    setState(() {
      if (raw != null) _detail = _TransferDetail.fromJson(raw);
      _isLoading = false;
    });
  }

  void _openReceive() {
    if (_detail == null) return;
    final tc = ThemeColor.instance..update(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => _ReceiveSheet(
        detail: _detail!,
        onSuccess: () {
          Navigator.pop(context); // close sheet
          _loadDetail(); // refresh
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    // Use initial data while loading
    final status = _detail?.status ?? widget.transfer.status ?? '';
    final isInTransit = status == 'in_transit';

    return Scaffold(
      backgroundColor: tc.bg,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              top + 14,
              AppSpacing.gutter,
              14,
            ),
            decoration: BoxDecoration(
              color: tc.bg,
              border: Border(bottom: BorderSide(color: tc.line)),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.maybePop(context),
                  child: SvgPicture.asset(
                    'assets/icons/angle-left.svg',
                    width: 26,
                    height: 26,
                    colorFilter:
                        ColorFilter.mode(tc.ink, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Transfer Details',
                    style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
                  ),
                ),
              
                 
              ],
            ),
          ),

          // ── Scrollable body ──────────────────────────────────────────────────
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: tc.accent,
                      strokeWidth: 2,
                    ),
                  )
                : _detail == null
                ? Center(
                    child: Text(
                      'Failed to load transfer.',
                      style: AppText.body.copyWith(color: tc.ink3),
                    ),
                  )
                : RefreshIndicator(
                    color: tc.accent,
                    onRefresh: _loadDetail,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.gutter,
                        16,
                        AppSpacing.gutter,
                        24 + (isInTransit ? 80 : 0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HeroCard(detail: _detail!, tc: tc),
                          const SizedBox(height: 16),
                          _ItemsCard(detail: _detail!, tc: tc),
                          const SizedBox(height: 16),
                          _InfoCard(detail: _detail!, tc: tc),
                        ],
                      ),
                    ),
                  ),
          ),

          // ── Sticky CTA ───────────────────────────────────────────────────────
          if (!_isLoading && _detail != null && isInTransit)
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
                onTap: _openReceive,
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: tc.accent,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x29101214),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Confirm receipt',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Hero status card ─────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final _TransferDetail detail;
  final ThemeColor tc;

  const _HeroCard({required this.detail, required this.tc});

  @override
  Widget build(BuildContext context) {
    final isInTransit = detail.isInTransit;
    final isCancelled = detail.isCancelled;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C1E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status row
          Row(
            children: [
              if (isInTransit) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: tc.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'In transit',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ] else if (isCancelled) ...[
                const Icon(
                  Icons.cancel_rounded,
                  size: 16,
                  color: Color(0xFFD1453B),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Cancelled',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD1453B),
                  ),
                ),
              ] else ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: Color(0xFF10A36B),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Received',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10A36B),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                detail.referenceNo,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: Colors.white.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Route row
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FROM',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail.fromBranchName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: tc.accent,
                  size: 18,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'TO',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: Colors.white.withValues(alpha: 0.45),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail.toBranchName,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress bar
          Container(
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: isCancelled
                ? const SizedBox.shrink()
                : FractionallySizedBox(
                    widthFactor: isInTransit ? 0.55 : 1.0,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isInTransit
                            ? tc.accent
                            : const Color(0xFF10A36B),
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                    ),
                  ),
          ),

        ],
      ),
    );
  }

  String _fmtDate(String raw) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  String _fmtDateTime(String raw) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }
}

// ─── Items card ───────────────────────────────────────────────────────────────

class _ItemsCard extends StatelessWidget {
  final _TransferDetail detail;
  final ThemeColor tc;

  const _ItemsCard({required this.detail, required this.tc});

  @override
  Widget build(BuildContext context) {
    final items = detail.items;
    final isInTransit = detail.isInTransit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ITEMS',
                style: AppText.label.copyWith(color: tc.ph),
              ),             
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: tc.surface,
            border: Border.all(color: tc.line),
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          child: Column(
            children: [
              // Header row
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Product',
                        style: AppText.label.copyWith(color: tc.ph),
                      ),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        'Sent',
                        style: AppText.label.copyWith(color: tc.ph),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (!isInTransit)
                      SizedBox(
                        width: 64,
                        child: Text(
                          'Received',
                          style: AppText.label.copyWith(color: tc.ph),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
              Divider(color: tc.line2, height: 1),

              // Item rows
              for (int i = 0; i < items.length; i++) ...[
                Padding(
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
                              items[i].productName,
                              style: AppText.body.copyWith(color: tc.ink),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (items[i].sku != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                items[i].sku!,
                                style: AppText.mono.copyWith(
                                  color: tc.ink3,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 56,
                        child: Text(
                          '${items[i].quantity}',
                          style: AppText.body.copyWith(
                            color: tc.ink2,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (!isInTransit)
                        SizedBox(
                          width: 64,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (items[i].receivedQuantity != null &&
                                  items[i].receivedQuantity! ==
                                      items[i].quantity)
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 12,
                                  color: tc.emInk,
                                )
                              else if (items[i].receivedQuantity != null &&
                                  items[i].receivedQuantity! <
                                      items[i].quantity)
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 12,
                                  color: tc.amberInk,
                                ),
                              const SizedBox(width: 4),
                              Text(
                                '${items[i].receivedQuantity ?? 0}',
                                style: AppText.body.copyWith(
                                  color: _receivedColor(
                                    items[i].receivedQuantity,
                                    items[i].quantity,
                                    tc,
                                  ),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                if (i < items.length - 1)
                  Divider(
                    color: tc.line2,
                    height: 1,
                    indent: AppSpacing.s16,
                  ),
              ],

              // Total row
              if (items.isNotEmpty) ...[
                Divider(color: tc.line2, height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: AppSpacing.s12,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Total qty',
                        style: AppText.meta.copyWith(color: tc.ink3),
                      ),
                      const Spacer(),
                      Text(
                        '${items.fold(0, (s, i) => s + i.quantity)} sent',
                        style: AppText.meta.copyWith(
                          color: tc.ink2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (!isInTransit) ...[
                        Text(
                          ' · ',
                          style: AppText.meta.copyWith(color: tc.ink3),
                        ),
                        Text(
                          '${items.fold(0, (s, i) => s + (i.receivedQuantity ?? 0))} received',
                          style: AppText.meta.copyWith(
                            color: tc.emInk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Color _receivedColor(int? received, int qty, ThemeColor tc) {
    if (received == null) return tc.ink3;
    if (received == qty) return tc.emInk;
    if (received < qty) return tc.amberInk;
    return tc.ink2;
  }
}

// ─── Info card ────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final _TransferDetail detail;
  final ThemeColor tc;

  const _InfoCard({required this.detail, required this.tc});

  @override
  Widget build(BuildContext context) {
    final rows = <_InfoRow>[];

    rows.add(_InfoRow(
      icon: Icons.calendar_today_outlined,
      label: 'Transfer Date',
      value: _fmtDate(detail.transferDate),
    ));

    if (detail.createdAt != null) {
      rows.add(_InfoRow(
        icon: Icons.access_time_rounded,
        label: 'Date',
        value: _fmtDate(detail.createdAt!),
      ));
    }

    if (detail.createdByName != null) {
      rows.add(_InfoRow(
        icon: Icons.person_outline_rounded,
        label: 'Created by',
        value: detail.createdByName!,
      ));
    }

    if (!detail.isInTransit && detail.receivedByName != null) {
      rows.add(_InfoRow(
        icon: Icons.how_to_reg_outlined,
        label: 'Received by',
        value: detail.receivedByName!,
      ));
    }

    if (!detail.isInTransit && detail.receivedAt != null) {
      rows.add(_InfoRow(
        icon: Icons.check_circle_outline_rounded,
        label: 'Received at',
        value: _fmtDateTime(detail.receivedAt!),
      ));
    }

    final hasNotes =
        detail.notes != null && detail.notes!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INFORMATION',
          style: AppText.label.copyWith(color: tc.ph),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: tc.surface,
            border: Border.all(color: tc.line),
            borderRadius: BorderRadius.circular(AppRadius.tile),
          ),
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                _InfoTile(row: rows[i], tc: tc),
                if (i < rows.length - 1)
                  Divider(
                    color: tc.line2,
                    height: 1,
                    indent: 52,
                  ),
              ],
              if (hasNotes) ...[
                Divider(color: tc.line2, height: 1, indent: 52),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: AppSpacing.s12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.notes_rounded,
                        size: 18,
                        color: tc.ink3,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notes',
                              style: AppText.meta.copyWith(color: tc.ink3),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              detail.notes!,
                              style: AppText.body.copyWith(
                                color: tc.ink,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _fmtDate(String raw) {
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  String _fmtDateTime(String raw) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _InfoTile extends StatelessWidget {
  final _InfoRow row;
  final ThemeColor tc;

  const _InfoTile({required this.row, required this.tc});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Icon(row.icon, size: 18, color: tc.ink3),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              row.label,
              style: AppText.body.copyWith(
                color: tc.ink3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            row.value,
            style: AppText.body.copyWith(
              color: tc.ink2,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Receive sheet ────────────────────────────────────────────────────────────

class _ReceiveSheet extends StatefulWidget {
  final _TransferDetail detail;
  final VoidCallback onSuccess;

  const _ReceiveSheet({
    required this.detail,
    required this.onSuccess,
  });

  @override
  State<_ReceiveSheet> createState() => _ReceiveSheetState();
}

class _ReceiveSheetState extends State<_ReceiveSheet> {
  late List<_DetailItem> _items;
  bool _isSubmitting = false;
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Deep-copy items so we can mutate receiveQty
    _items = widget.detail.items
        .map(
          (i) => _DetailItem(
            transferItemId: i.transferItemId,
            productId: i.productId,
            productName: i.productName,
            sku: i.sku,
            quantity: i.quantity,
            receivedQuantity: i.receivedQuantity,
            receiveQty: i.quantity,
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final items = _items
        .map((i) => {
              'transfer_item_id': i.transferItemId,
              'received_quantity': i.receiveQty,
            })
        .toList();

    final ok = await context.read<StockTransferProvider>().receiveTransfer(
          widget.detail.id,
          items,
          notes: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (ok) widget.onSuccess();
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
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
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
                      const Text(
                        'Confirm Receipt',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.detail.referenceNo,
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

          // Items + notes
          Flexible(
            child: SingleChildScrollView(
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
                      borderRadius: BorderRadius.circular(AppRadius.tile),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < _items.length; i++) ...[
                          _ReceiveItemRow(
                            tc: tc,
                            item: _items[i],
                            onChanged: (v) =>
                                setState(() => _items[i].receiveQty = v),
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
                      borderRadius: BorderRadius.circular(AppRadius.field),
                    ),
                    child: TextField(
                      controller: _noteCtrl,
                      minLines: 2,
                      maxLines: 4,
                      style: AppText.body.copyWith(color: tc.ink),
                      decoration: InputDecoration(
                        hintText: 'Notes (optional)',
                        hintStyle: AppText.body.copyWith(color: tc.ph),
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

          // Submit CTA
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
              onTap: _isSubmitting ? null : _submit,
              child: Container(
                height: 54,
                decoration: BoxDecoration(
                  color: _isSubmitting ? tc.disabledBg : tc.emInk,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  boxShadow: _isSubmitting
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
                    color:
                        _isSubmitting ? tc.disabledInk : Colors.white,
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

class _ReceiveItemRow extends StatelessWidget {
  final ThemeColor tc;
  final _DetailItem item;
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
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Btn(
                icon: Icons.remove,
                enabled: item.receiveQty > 0,
                onTap: () => onChanged(item.receiveQty - 1),
                tc: tc,
              ),
              SizedBox(
                width: 36,
                child: Text(
                  '${item.receiveQty}',
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(
                    color: tc.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              _Btn(
                icon: Icons.add,
                enabled: item.receiveQty < item.quantity,
                onTap: () => onChanged(item.receiveQty + 1),
                tc: tc,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final ThemeColor tc;

  const _Btn({
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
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

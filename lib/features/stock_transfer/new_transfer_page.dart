import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../branch/branch_model.dart';
import '../branch/branch_provider.dart';
import '../product/product_model.dart';
import '../product/product_provider.dart';
import 'stock_transfer_provider.dart';

// ─── Page ────────────────────────────────────────────────────────────────────

class NewTransferPage extends StatefulWidget {
  /// Pass [editId] + pre-fill params to enter edit mode.
  final int? editId;
  final int? preFromBranchId;
  final String? preFromBranchName;
  final int? preToBranchId;
  final String? preToBranchName;
  final String? preDate;
  final String? preNotes;

  const NewTransferPage({
    super.key,
    this.editId,
    this.preFromBranchId,
    this.preFromBranchName,
    this.preToBranchId,
    this.preToBranchName,
    this.preDate,
    this.preNotes,
  });

  @override
  State<NewTransferPage> createState() => _NewTransferPageState();
}

class _NewTransferPageState extends State<NewTransferPage> {
  int _step = 0; // 0=branches 1=items 2=review

  // Step 1
  BranchEntity? _fromBranch;
  BranchEntity? _toBranch;
  DateTime _transferDate = DateTime.now();

  // Step 2
  final Map<int, int> _itemQtys = {}; // product.id → qty
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  // Step 3
  final TextEditingController _noteCtrl = TextEditingController();
  bool _isSubmitting = false;

  bool get _isEditMode => widget.editId != null;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(
      () => setState(() => _searchQuery = _searchCtrl.text.toLowerCase()),
    );

    // Pre-fill from edit params
    if (widget.preFromBranchId != null) {
      _fromBranch = BranchEntity(
        id: widget.preFromBranchId,
        name: widget.preFromBranchName,
        status: 'active',
      );
    }
    if (widget.preToBranchId != null) {
      _toBranch = BranchEntity(
        id: widget.preToBranchId,
        name: widget.preToBranchName,
        status: 'active',
      );
    }
    if (widget.preDate != null) {
      _transferDate = DateTime.tryParse(widget.preDate!) ?? DateTime.now();
    }
    if (widget.preNotes != null) {
      _noteCtrl.text = widget.preNotes!;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bp = context.read<BranchProvider>();
      if (bp.branches.isEmpty) bp.loadBranches(isRefresh: true);

      final pp = context.read<ProductProvider>();
      if (pp.products.isEmpty) pp.loadProducts(isRefresh: true);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  List<ProductEntity> _filteredProducts(List<ProductEntity> products) {
    final active =
        products.where((p) => p.status == 'active' && p.syncStatus != 'deleted').toList();
    if (_searchQuery.isEmpty) return active;
    return active.where((p) {
      final q = _searchQuery.toLowerCase();
      return (p.name?.toLowerCase().contains(q) == true) ||
          (p.sku?.toLowerCase().contains(q) == true);
    }).toList();
  }

  int get _selectedCount => _itemQtys.values.where((q) => q > 0).length;
  int get _totalUnits => _itemQtys.values.fold(0, (s, q) => s + q);

  void _toggleItem(ProductEntity p) {
    setState(() {
      final id = p.id!;
      if ((_itemQtys[id] ?? 0) > 0) {
        _itemQtys.remove(id);
      } else {
        _itemQtys[id] = 1;
      }
    });
  }

  void _changeQty(ProductEntity p, int delta) {
    setState(() {
      final id = p.id!;
      final max = p.currentStock ?? 999999;
      final next = ((_itemQtys[id] ?? 0) + delta).clamp(0, max);
      if (next == 0) {
        _itemQtys.remove(id);
      } else {
        _itemQtys[id] = next;
      }
    });
  }

  void _goNext() {
    if (_step < 2) setState(() => _step++);
  }

  void _goBack() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickFrom() async {
    final result = await _showBranchPicker(excludedId: _toBranch?.id);
    if (result != null) setState(() => _fromBranch = result);
  }

  Future<void> _pickTo() async {
    final result = await _showBranchPicker(excludedId: _fromBranch?.id);
    if (result != null) setState(() => _toBranch = result);
  }

  Future<BranchEntity?> _showBranchPicker({int? excludedId}) {
    final tc = ThemeColor.instance..update(context);
    return showModalBottomSheet<BranchEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => _BranchPickerSheet(excludedId: excludedId),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transferDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: const Color(0xFF2B50E0),
            onSurface: const Color(0xFF1A1C1E),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _transferDate = picked);
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final items = _itemQtys.entries
        .map((e) => {'product_id': e.key, 'quantity': e.value})
        .toList();

    final provider = context.read<StockTransferProvider>();
    bool ok;

    if (_isEditMode) {
      ok = await provider.updateTransfer(
        id: widget.editId!,
        fromBranchId: _fromBranch!.id!,
        toBranchId: _toBranch!.id!,
        transferDate: DateFormat('yyyy-MM-dd').format(_transferDate),
        items: items,
        notes:
            _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      );
    } else {
      ok = await provider.createTransfer(
        fromBranchId: _fromBranch!.id!,
        toBranchId: _toBranch!.id!,
        transferDate: DateFormat('yyyy-MM-dd').format(_transferDate),
        items: items,
        notes:
            _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      );
    }

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: tc.bg,
        body: Column(
          children: [
            _StepHeader(
              step: _step,
              topPadding: top,
              onBack: _goBack,
              tc: tc,
              isEdit: _isEditMode,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _buildStepContent(tc),
                ),
              ),
            ),
            _buildBottomBar(tc, bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent(ThemeColor tc) {
    switch (_step) {
      case 0:
        return _Step1Content(
          tc: tc,
          fromBranch: _fromBranch,
          toBranch: _toBranch,
          transferDate: _transferDate,
          onPickFrom: _pickFrom,
          onPickTo: _pickTo,
          onPickDate: _pickDate,
        );
      case 1:
        return Consumer<ProductProvider>(
          builder: (_, pp, __) => _Step2Content(
            tc: tc,
            searchCtrl: _searchCtrl,
            filteredProducts: _filteredProducts(pp.products),
            isLoadingProducts: pp.isLoading && pp.products.isEmpty,
            itemQtys: _itemQtys,
            onToggle: _toggleItem,
            onChangeQty: _changeQty,
          ),
        );
      case 2:
        return Consumer<ProductProvider>(
          builder: (_, pp, __) => _Step3Content(
            tc: tc,
            fromBranch: _fromBranch!,
            toBranch: _toBranch!,
            transferDate: _transferDate,
            itemQtys: _itemQtys,
            allProducts: pp.products,
            noteCtrl: _noteCtrl,
            onEditItems: () => setState(() => _step = 1),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBottomBar(ThemeColor tc, double bottomPadding) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.s14,
        AppSpacing.gutter,
        bottomPadding + AppSpacing.s20,
      ),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(top: BorderSide(color: tc.line)),
      ),
      child: _buildBottomContent(tc),
    );
  }

  Widget _buildBottomContent(ThemeColor tc) {
    if (_step == 0) {
      final canContinue = _fromBranch != null &&
          _toBranch != null &&
          _fromBranch!.id != _toBranch!.id;
      return _PrimaryButton(
        label: 'Continue',
        enabled: canContinue,
        onTap: _goNext,
        tc: tc,
      );
    }

    if (_step == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_selectedCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s10),
              child: Text(
                '$_selectedCount item${_selectedCount == 1 ? '' : 's'} selected · $_totalUnits Qty',
                style: AppText.meta.copyWith(color: tc.ink2),
              ),
            ),
          _PrimaryButton(
            label: 'Continue',
            enabled: _selectedCount > 0,
            onTap: _goNext,
            tc: tc,
          ),
        ],
      );
    }

    // Step 2: review
    return _PrimaryButton(
      label: _isSubmitting
          ? 'Please wait…'
          : _isEditMode
          ? 'Update transfer'
          : 'Create transfer',
      enabled: !_isSubmitting,
      onTap: _submit,
      tc: tc,
    );
  }
}

// ─── Step header ─────────────────────────────────────────────────────────────

class _StepHeader extends StatelessWidget {
  final int step;
  final double topPadding;
  final VoidCallback onBack;
  final ThemeColor tc;
  final bool isEdit;

  const _StepHeader({
    required this.step,
    required this.topPadding,
    required this.onBack,
    required this.tc,
    this.isEdit = false,
  });

  static const _stepLabels = ['BRANCHES', 'ITEMS', 'REVIEW'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: tc.bg,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        topPadding + AppSpacing.s14,
        AppSpacing.gutter,
        AppSpacing.s14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: Text(
                  step == 0 ? 'Cancel' : 'Back',
                  style: AppText.body.copyWith(color: tc.ink2),
                ),
              ),
              const Spacer(),
              Text(
                isEdit ? 'Edit transfer' : 'New transfer',
                style: AppText.body.copyWith(color: tc.ink),
              ),
              const Spacer(),
              Text(
                '${step + 1} / 3',
                style: AppText.meta.copyWith(color: tc.ink3),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= step
                              ? tc.accent
                              : const Color(0xFFE2E2DE),
                          borderRadius: BorderRadius.circular(AppRadius.chip),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _stepLabels[i],
                        style: AppText.label.copyWith(
                          color: i <= step
                              ? tc.accent
                              : const Color(0xFFB0B5BB),
                          letterSpacing: 0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Step 1: Branch + date ────────────────────────────────────────────────────

class _Step1Content extends StatelessWidget {
  final ThemeColor tc;
  final BranchEntity? fromBranch;
  final BranchEntity? toBranch;
  final DateTime transferDate;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onPickDate;

  const _Step1Content({
    required this.tc,
    required this.fromBranch,
    required this.toBranch,
    required this.transferDate,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.s16,
        AppSpacing.gutter,
        AppSpacing.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onPickFrom,
            child: _FromToField(
              tc: tc,
              label: 'FROM',
              branch: fromBranch,
              active: fromBranch == null,
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: tc.ph,
                size: 22,
              ),
            ),
          ),

          GestureDetector(
            onTap: onPickTo,
            child: _FromToField(
              tc: tc,
              label: 'TO',
              branch: toBranch,
              active: toBranch == null && fromBranch != null,
            ),
          ),

          const SizedBox(height: AppSpacing.s16),

          // Date picker row
          Text(
            'TRANSFER DATE',
            style: AppText.label.copyWith(color: tc.ph),
          ),
          const SizedBox(height: AppSpacing.s8),
          GestureDetector(
            onTap: onPickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s14,
              ),
              decoration: BoxDecoration(
                color: tc.surface,
                border: Border.all(color: tc.line),
                borderRadius: BorderRadius.circular(AppRadius.tile),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: tc.ph,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Text(
                    DateFormat('dd MMM yyyy').format(transferDate),
                    style: AppText.rowTitle.copyWith(color: tc.ink),
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right, color: tc.ink3, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FromToField extends StatelessWidget {
  final ThemeColor tc;
  final String label;
  final BranchEntity? branch;
  final bool active;

  const _FromToField({
    required this.tc,
    required this.label,
    this.branch,
    this.active = false,
  });

  String _initials(String name) {
    final parts = name.trim().split(' ');
    return (parts.length >= 2
            ? '${parts[0][0]}${parts[1][0]}'
            : parts[0][0])
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasBranch = branch != null;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(
          color: active ? tc.accent : tc.line,
          width: active ? 1.5 : 1.0,
        ),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        boxShadow: active
            ? [
                BoxShadow(
                  color: tc.accent.withValues(alpha: 0.10),
                  spreadRadius: 4,
                  blurRadius: 0,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          if (hasBranch) ...[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tc.iconSq,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(branch!.name ?? '?'),
                style: AppText.body.copyWith(color: tc.ink, fontSize: 13),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
          ] else ...[
            Icon(
              Icons.location_on_outlined,
              color: active ? tc.accent : tc.ph,
              size: 18,
            ),
            const SizedBox(width: AppSpacing.s12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppText.label.copyWith(
                    color: active ? tc.accent : tc.ph,
                  ),
                ),
                const SizedBox(height: 3),
                if (hasBranch) ...[
                  Text(
                    branch!.name ?? '—',
                    style: AppText.rowTitle.copyWith(color: tc.ink),
                  ),                  
                ] else
                  Text(
                    'Select branch',
                    style: AppText.body.copyWith(color: tc.ph),
                  ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: tc.ink3, size: 18),
        ],
      ),
    );
  }
}

// ─── Branch picker sheet ──────────────────────────────────────────────────────

class _BranchPickerSheet extends StatefulWidget {
  final int? excludedId;

  const _BranchPickerSheet({this.excludedId});

  @override
  State<_BranchPickerSheet> createState() => _BranchPickerSheetState();
}

class _BranchPickerSheetState extends State<_BranchPickerSheet> {
  final TextEditingController _ctrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() => _query = _ctrl.text.toLowerCase()));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Consumer<BranchProvider>(
      builder: (_, bp, __) {
        final branches = bp.branches
            .where(
              (b) =>
                  b.status == 'active' &&
                  b.syncStatus != 'deleted' &&
                  b.id != widget.excludedId,
            )
            .where((b) {
              if (_query.isEmpty) return true;
              return (b.name?.toLowerCase().contains(_query) == true) ||
                  (b.code?.toLowerCase().contains(_query) == true) ||
                  (b.city?.toLowerCase().contains(_query) == true);
            })
            .toList();

        return Container(
          decoration: BoxDecoration(
            color: tc.bg,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sheet),
            ),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  8,
                  AppSpacing.gutter,
                  0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select Branch',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: tc.ink,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.close, color: tc.ink3, size: 20),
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
                child: _SearchField(tc: tc, controller: _ctrl, hint: 'Search'),
              ),
              const SizedBox(height: 8),
              if (bp.isLoading && branches.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: tc.accent,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      8,
                      AppSpacing.gutter,
                      bottom + 20,
                    ),
                    itemCount: branches.length,
                    separatorBuilder: (_, _) =>
                        Divider(color: tc.line2, height: 1),
                    itemBuilder: (_, i) => _BranchRow(
                      tc: tc,
                      branch: branches[i],
                      onTap: () => Navigator.pop(context, branches[i]),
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

class _BranchRow extends StatelessWidget {
  final ThemeColor tc;
  final BranchEntity branch;
  final VoidCallback onTap;

  const _BranchRow({
    required this.tc,
    required this.branch,
    required this.onTap,
  });

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    return (parts.length >= 2
            ? '${parts[0][0]}${parts[1][0]}'
            : parts[0][0])
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tc.surface,
                border: Border.all(color: tc.line, width: 1),
                borderRadius: BorderRadius.circular(AppRadius.card),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A101214),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                  BoxShadow(
                    color: Color(0x09101214),
                    blurRadius: 22,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(branch.name),
                style: AppText.body.copyWith(color: tc.ink2, fontSize: 13),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.name ?? '—',
                    style: AppText.rowTitle.copyWith(color: tc.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: tc.ink3, size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Step 2: Product selection ────────────────────────────────────────────────

class _Step2Content extends StatelessWidget {
  final ThemeColor tc;
  final TextEditingController searchCtrl;
  final List<ProductEntity> filteredProducts;
  final bool isLoadingProducts;
  final Map<int, int> itemQtys;
  final ValueChanged<ProductEntity> onToggle;
  final void Function(ProductEntity, int) onChangeQty;

  const _Step2Content({
    required this.tc,
    required this.searchCtrl,
    required this.filteredProducts,
    required this.isLoadingProducts,
    required this.itemQtys,
    required this.onToggle,
    required this.onChangeQty,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingProducts) {
      return Center(
        child: CircularProgressIndicator(color: tc.accent, strokeWidth: 2),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.s8,
            AppSpacing.gutter,
            AppSpacing.s4,
          ),
          child: _SearchField(
            tc: tc,
            controller: searchCtrl,
            hint: 'Search',
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.s8,
              AppSpacing.gutter,
              AppSpacing.s20,
            ),
            itemCount: filteredProducts.length,
            separatorBuilder: (_, _) =>
                Divider(color: tc.line2, height: 1),
            itemBuilder: (_, i) {
              final p = filteredProducts[i];
              final qty = itemQtys[p.id] ?? 0;
              return _ProductRow(
                tc: tc,
                product: p,
                qty: qty,
                isSelected: qty > 0,
                onToggle: () => onToggle(p),
                onDecrease: () => onChangeQty(p, -1),
                onIncrease: () => onChangeQty(p, 1),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  final ThemeColor tc;
  final ProductEntity product;
  final int qty;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _ProductRow({
    required this.tc,
    required this.product,
    required this.qty,
    required this.isSelected,
    required this.onToggle,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final isLow = product.isLowStock;
    final isOut = product.isOutOfStock;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggle,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? tc.accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? tc.accent : tc.line,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 13)
                  : null,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name ?? '—',
                  style: AppText.rowTitle.copyWith(color: tc.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    // if (product.sku != null)
                    //   Text(
                    //     product.sku!,
                    //     style: AppText.mono
                    //         .copyWith(color: tc.ink2, fontSize: 12),
                    //   ),
                    Flexible(
                      child: Text(
                        '${product.currentStock ?? 0} in stock${isLow ? ' (low)' : isOut ? ' (out)' : ''}',
                        style: AppText.meta.copyWith(
                          color: isOut
                              ? tc.redInk
                              : isLow
                              ? tc.amberInk
                              : tc.ink3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          if (isSelected)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _QtyBtn(icon: Icons.remove, onTap: onDecrease, tc: tc),
                SizedBox(
                  width: 36,
                  child: Text(
                    '$qty',
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(
                      color: tc.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                _QtyBtn(icon: Icons.add, onTap: onIncrease, tc: tc),
              ],
            )
          else
            GestureDetector(
              onTap: onToggle,
              child: Text(
                'Add',
                style: AppText.body.copyWith(color: tc.accent),
              ),
            ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final ThemeColor tc;

  const _QtyBtn({required this.icon, required this.onTap, required this.tc});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tc.iconSq,
        ),
        child: Icon(icon, size: 15, color: tc.ink),
      ),
    );
  }
}

// ─── Step 3: Review ──────────────────────────────────────────────────────────

class _Step3Content extends StatelessWidget {
  final ThemeColor tc;
  final BranchEntity fromBranch;
  final BranchEntity toBranch;
  final DateTime transferDate;
  final Map<int, int> itemQtys;
  final List<ProductEntity> allProducts;
  final TextEditingController noteCtrl;
  final VoidCallback onEditItems;

  const _Step3Content({
    required this.tc,
    required this.fromBranch,
    required this.toBranch,
    required this.transferDate,
    required this.itemQtys,
    required this.allProducts,
    required this.noteCtrl,
    required this.onEditItems,
  });

  List<ProductEntity> get _selected =>
      allProducts.where((p) => (itemQtys[p.id] ?? 0) > 0).toList();

  int get _totalUnits => itemQtys.values.fold(0, (s, q) => s + q);

  @override
  Widget build(BuildContext context) {
    final items = _selected;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.s16,
        AppSpacing.gutter,
        AppSpacing.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Route summary card
          _RouteCard(
            tc: tc,
            fromBranch: fromBranch,
            toBranch: toBranch,
            transferDate: transferDate,
          ),

          const SizedBox(height: AppSpacing.s16),

          Row(
            children: [
              Text(
                'ITEMS',
                style: AppText.label.copyWith(color: tc.ph),
              ),
              const Spacer(),
              GestureDetector(
                onTap: onEditItems,
                child: Text(
                  'Edit',
                  style: AppText.body.copyWith(
                    color: tc.accent,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),

          // Items card
          Container(
            decoration: BoxDecoration(
              color: tc.surface,
              border: Border.all(color: tc.line),
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            items[i].name ?? '—',
                            style: AppText.body.copyWith(color: tc.ink),
                          ),
                        ),
                        Text(
                          '×${itemQtys[items[i].id]}',
                          style: AppText.body.copyWith(
                            color: tc.ink2,
                            fontFeatures: const [
                              FontFeature.tabularFigures(),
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
                          'Total',
                          style: AppText.body.copyWith(color: tc.ink),
                        ),
                        const Spacer(),
                        Text(
                          '${items.length} Product${items.length == 1 ? '' : 's'} . $_totalUnits Qty',
                          style: AppText.body.copyWith(color: tc.ink2),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.s16),

          Text(
            'NOTE FOR RECEIVER',
            style: AppText.label.copyWith(color: tc.ph),
          ),
          const SizedBox(height: AppSpacing.s8),
          Container(
            decoration: BoxDecoration(
              color: tc.fieldBg,
              border: Border.all(color: tc.line),
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: TextField(
              controller: noteCtrl,
              minLines: 3,
              maxLines: 5,
              style: AppText.body.copyWith(color: tc.ink),
              decoration: InputDecoration(
                hintText: 'Note for receiver (optional)',
                hintStyle: AppText.body.copyWith(color: tc.ph),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(AppSpacing.s14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteCard extends StatelessWidget {
  final ThemeColor tc;
  final BranchEntity fromBranch;
  final BranchEntity toBranch;
  final DateTime transferDate;

  const _RouteCard({
    required this.tc,
    required this.fromBranch,
    required this.toBranch,
    required this.transferDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FROM', style: AppText.label.copyWith(color: tc.ph)),
                    const SizedBox(height: 4),
                    Text(
                      fromBranch.name ?? '—',
                      style: AppText.rowTitle.copyWith(color: tc.ink),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s8,
                ),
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
                    Text('TO', style: AppText.label.copyWith(color: tc.ph)),
                    const SizedBox(height: 4),
                    Text(
                      toBranch.name ?? '—',
                      style: AppText.rowTitle.copyWith(color: tc.ink),
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Divider(color: tc.line2, height: 1),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Text(
                'Transfer Date',
                style: AppText.meta.copyWith(color: tc.ink3),
              ),
              const Spacer(),
              Text(
                DateFormat('dd MMM yyyy').format(transferDate),
                style: AppText.meta.copyWith(color: tc.ink2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Search field ─────────────────────────────────────────────────────────────

class _SearchField extends StatelessWidget {
  final ThemeColor tc;
  final TextEditingController controller;
  final String hint;

  const _SearchField({
    required this.tc,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: tc.fieldBg,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: TextField(
        controller: controller,
        style: AppText.body.copyWith(color: tc.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppText.body.copyWith(color: tc.ph),
          prefixIcon: Icon(Icons.search, color: tc.ph, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }
}

// ─── Primary button ───────────────────────────────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback? onTap;
  final ThemeColor tc;

  const _PrimaryButton({
    required this.label,
    required this.enabled,
    this.onTap,
    required this.tc,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 54,
        width: double.infinity,
        decoration: BoxDecoration(
          color: enabled ? tc.accent : tc.disabledBg,
          borderRadius: BorderRadius.circular(AppRadius.button),
          boxShadow: enabled
              ? [
                  const BoxShadow(
                    color: Color(0x29101214),
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: enabled ? Colors.white : tc.disabledInk,
          ),
        ),
      ),
    );
  }
}

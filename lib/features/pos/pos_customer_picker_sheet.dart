import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_loader.dart';
import '../../shared/widgets/custom_search_field.dart';
import '../customer/customer_model.dart';
import 'pos_provider.dart';

class PosCustomerPickerSheet extends StatefulWidget {
  const PosCustomerPickerSheet({super.key});

  @override
  State<PosCustomerPickerSheet> createState() =>
      _PosCustomerPickerSheetState();
}

class _PosCustomerPickerSheetState extends State<PosCustomerPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PosProvider>().searchCustomers('');
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      context.read<PosProvider>().searchCustomers(v);
    });
  }

  void _select(CustomerEntity? c) {
    context.read<PosProvider>().setCustomer(c);
    Navigator.pop(context);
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
          Padding(
            padding: const EdgeInsets.only(top: 12),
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
              14,
              AppSpacing.gutter,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Select Customer',
                    style: AppText.sectionHead.copyWith(color: tc.ink),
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
              14,
              AppSpacing.gutter,
              0,
            ),
            child: CustomSearchField(
              height: 46,
              hintText: 'Search by name or phone',
              controller: _searchCtrl,
              onChanged: _onChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              12,
              AppSpacing.gutter,
              0,
            ),
            child: GestureDetector(
              onTap: () => _select(null),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: tc.surface,
                  border: Border.all(color: tc.line),
                  borderRadius: BorderRadius.circular(AppRadius.field),
                ),
                child: Row(
                  children: [
                    Icon(Icons.person_off_outlined, size: 18, color: tc.ink2),
                    const SizedBox(width: 10),
                    Text(
                      'Walk-in customer (no customer)',
                      style: AppText.body.copyWith(color: tc.ink2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: Consumer<PosProvider>(
              builder: (_, prov, _) {
                if (prov.customerSearching && prov.customerResults.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: CustomLoader(),
                  );
                }
                if (prov.customerResults.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No customers found',
                        style: AppText.meta.copyWith(color: tc.ink3),
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    0,
                    AppSpacing.gutter,
                    bottom + 16,
                  ),
                  itemCount: prov.customerResults.length,
                  itemBuilder: (_, i) {
                    final c = prov.customerResults[i];
                    return _CustomerResultRow(
                      customer: c,
                      onTap: () => _select(c),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerResultRow extends StatelessWidget {
  final CustomerEntity customer;
  final VoidCallback onTap;

  const _CustomerResultRow({required this.customer, required this.onTap});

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
    ];
    if (name.isEmpty) return colors[0];
    final hash = name.codeUnits.fold(0, (prev, c) => prev + c);
    return colors[hash % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final name = customer.name ?? '';
    final avatarColor = _avatarColor(name);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tc.surface,
          border: Border.all(color: tc.line),
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: tc.isDark ? 0.25 : 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(name),
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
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
                    name.isEmpty ? '—' : name,
                    style: AppText.body.copyWith(color: tc.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    customer.phone ?? '—',
                    style: AppText.meta.copyWith(color: tc.ink3),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: tc.ink3),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/confirmation_modal.dart';
import '../../shared/widgets/custom_loader.dart';
import 'pos_cart_page.dart';
import 'pos_model.dart';
import 'pos_provider.dart';

class PosHeldSalesSheet extends StatefulWidget {
  const PosHeldSalesSheet({super.key});

  @override
  State<PosHeldSalesSheet> createState() => _PosHeldSalesSheetState();
}

class _PosHeldSalesSheetState extends State<PosHeldSalesSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PosProvider>().loadHeldSales();
    });
  }

  Future<void> _resume(PosHeldSaleEntity held) async {
    final provider = context.read<PosProvider>();
    await provider.resumeHeldSale(held);
    if (!mounted) return;
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PosCartPage()),
    );
  }

  void _confirmDelete(PosHeldSaleEntity held) {
    showConfirmationDialog(
      context: context,
      title: 'Delete Draft',
      description:
          'Permanently delete ${held.referenceNo ?? 'this draft'}? This cannot be undone.',
      confirmText: 'Delete',
      onConfirm: () async => context.read<PosProvider>().deleteHeldSale(held),
    );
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
        maxHeight: MediaQuery.of(context).size.height * 0.60,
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
              8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent Drafts',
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
          Flexible(
            child: Consumer<PosProvider>(
              builder: (_, prov, _) {
                if (prov.heldLoading && prov.heldSales.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: CustomLoader(),
                  );
                }
                if (prov.heldSales.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'No held sales',
                        style: AppText.meta.copyWith(color: tc.ink3),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    4,
                    AppSpacing.gutter,
                    bottom + 20,
                  ),
                  itemCount: prov.heldSales.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final held = prov.heldSales[i];
                    return _HeldSaleRow(
                      held: held,
                      onResume: () => _resume(held),
                      onDelete: () => _confirmDelete(held),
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

class _HeldSaleRow extends StatelessWidget {
  final PosHeldSaleEntity held;
  final VoidCallback onResume;
  final VoidCallback onDelete;

  const _HeldSaleRow({
    required this.held,
    required this.onResume,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      decoration: BoxDecoration(
        color: tc.fieldBg,
        border: Border.all(color: tc.line),
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  held.referenceNo ?? '—',
                  style: AppText.mono.copyWith(color: tc.ink, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  '${held.itemCount} item(s)'
                  '${held.customerName != null ? ' · ${held.customerName}' : ''}',
                  style: AppText.meta.copyWith(color: tc.ink3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onResume,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              decoration: BoxDecoration(
                color: tc.accent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  const Text(
                    'Resume',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                border: Border.all(color: tc.redInk, width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.delete_outline_rounded,
                size: 17,
                color: tc.redInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

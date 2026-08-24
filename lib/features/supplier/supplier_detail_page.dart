import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/form_widgets.dart';

import 'supplier_model.dart';
import 'supplier_provider.dart';
import 'update_supplier.dart';

class SupplierDetailPage extends StatelessWidget {
  final SupplierEntity supplier;

  const SupplierDetailPage({super.key, required this.supplier});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Scaffold(
      backgroundColor: tc.bg,

      body: SafeArea(
        child: Column(
          children: [
            _Header(supplier),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  20,
                  AppSpacing.gutter,
                  110,
                ),
                child: Column(
                  children: [
                    _AvatarSection(supplier),

                    const SizedBox(height: 22),

                    _BalanceCards(supplier),

                    const SizedBox(height: 16),

                    _BalanceInfo(),

                    const SizedBox(height: 16),

                    _InfoCard(supplier),

                    if ((supplier.notes ?? "").trim().isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _NotesCard(supplier),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: _EditCTA(supplier: supplier),
    );
  }
}

class _Header extends StatelessWidget {
  final SupplierEntity supplier;

  const _Header(this.supplier);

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
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(30),
            child: SvgPicture.asset(
              'assets/icons/angle-left.svg',
              width: 26,
              height: 26,
              colorFilter: ColorFilter.mode(tc.ink, BlendMode.srcIn),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              t.details,
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),

          InkWell(
            onTap: () {
              final provider = context.read<SupplierProvider>();

              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                barrierColor: tc.sheetBarrierColor,
                builder: (_) => ChangeNotifierProvider.value(
                  value: provider,
                  child: UpdateSupplierSheet(supplier: supplier),
                ),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tc.accent,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_outlined,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarSection extends StatelessWidget {
  final SupplierEntity supplier;

  const _AvatarSection(this.supplier);

  String initials(String value) {
    if (value.trim().isEmpty) {
      return "?";
    }

    final parts = value.trim().split(" ");

    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }

    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(color: tc.surface, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            initials(supplier.name ?? ""),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: tc.ink,
            ),
          ),
        ),

        const SizedBox(height: 16),

        Text(
          supplier.name ?? "-",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: tc.ink,
          ),
        ),

        if ((supplier.companyName ?? "").isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              supplier.companyName!,
              style: TextStyle(fontSize: 15, color: tc.ink2),
            ),
          ),

        const SizedBox(height: 12),

        _StatusBadge(supplier.status),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String? status;

  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final bool active = (status ?? "").toLowerCase() == "active";

    final color = active ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),

      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(50),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3, backgroundColor: color),

          const SizedBox(width: 6),

          Text(
            active ? t.active : t.inactive,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _BalanceCards extends StatelessWidget {
  final SupplierEntity supplier;

  const _BalanceCards(this.supplier);

  String _money(String? value) {
    final d = double.tryParse(value ?? "0") ?? 0;
    return d.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final current = double.tryParse(supplier.currentBalance ?? "0") ?? 0;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: _money(supplier.openingBalance),
            label: t.opening,
            valueColor: tc.ink,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _StatCard(
            value: _money(supplier.currentBalance),
            label: t.current,
            valueColor: current >= 0 ? Colors.red : Colors.green,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _StatCard(
            value: supplier.id?.toString() ?? "-",
            label: t.supplierId,
            valueColor: tc.ink,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _StatCard({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),

      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: tc.line),
      ),

      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),

          const SizedBox(height: 4),

          Text(label, style: TextStyle(fontSize: 12, color: tc.ink3)),
        ],
      ),
    );
  }
}

class _BalanceInfo extends StatelessWidget {
  const _BalanceInfo();

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xffEEF8F2),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.grey.shade700),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              "Positive balance means you owe this supplier. Negative balance means supplier owes you (credit).",
              style: TextStyle(
                height: 1.45,
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final SupplierEntity supplier;

  const _InfoCard(this.supplier);

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: tc.line),
      ),

      child: Column(
        children: [
          _InfoRow(title: t.phone, value: supplier.phone),

          Divider(height: 1, color: tc.line),

          _InfoRow(title: t.email, value: supplier.email),

          Divider(height: 1, color: tc.line),

          _InfoRow(title: t.paymentTerms, value: supplier.paymentTerms),

          Divider(height: 1, color: tc.line),

          _InfoRow(title: t.status, value: supplier.status),

          Divider(height: 1, color: tc.line),

          _InfoRow(title: t.address, value: supplier.address, last: true),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String? value;
  final bool last;

  const _InfoRow({required this.title, required this.value, this.last = false});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            width: 110,
            child: Text(title, style: TextStyle(color: tc.ink3, fontSize: 13)),
          ),

          Expanded(
            child: Text(
              (value == null || value!.isEmpty) ? "-" : value!,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: tc.ink,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  final SupplierEntity supplier;

  const _NotesCard(this.supplier);

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: tc.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.notes,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tc.ink3,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            supplier.notes ?? "-",
            style: TextStyle(fontSize: 14, height: 1.6, color: tc.ink),
          ),
        ],
      ),
    );
  }
}

class _EditCTA extends StatelessWidget {
  final SupplierEntity supplier;

  const _EditCTA({required this.supplier});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        12,
        AppSpacing.gutter,
        bottomPad + 12,
      ),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(top: BorderSide(color: tc.line, width: 1)),
      ),
      child: AppFormSubmitButton(
        text: t.editSupplier,
        onPressed: () => _openEdit(context),
      ),
    );
  }

  void _openEdit(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final provider = context.read<SupplierProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateSupplierSheet(supplier: supplier),
      ),
    );
  }
}

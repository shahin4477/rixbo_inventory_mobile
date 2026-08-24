import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'customer_model.dart';
import 'customer_provider.dart';
import 'update_customer.dart';

class CustomerDetailPage extends StatelessWidget {
  final CustomerEntity customer;

  const CustomerDetailPage({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Scaffold(
      backgroundColor: tc.bg,
      body: SafeArea(
        child: Column(
          children: [
            _DetailHeader(customer: customer),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.s20,
                  AppSpacing.gutter,
                  100,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AvatarSection(customer: customer),
                    const SizedBox(height: AppSpacing.s20),
                    _StatCards(customer: customer),
                    const SizedBox(height: AppSpacing.s16),
                    _ContactCard(customer: customer),
                    if ((customer.notes ?? '').isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s16),
                      _NotesCard(customer: customer),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _EditCTA(customer: customer),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _DetailHeader extends StatelessWidget {
  final CustomerEntity customer;

  const _DetailHeader({required this.customer});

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
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              t.details,
              style: AppText.title.copyWith(color: tc.ink, fontSize: 26),
            ),
          ),
          GestureDetector(
            onTap: () => _openEdit(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tc.accent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_outlined,
                  size: 17, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final provider = context.read<CustomerProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateCustomerSheet(customer: customer),
      ),
    );
  }
}

// ─── Avatar section ───────────────────────────────────────────────────────────

class _AvatarSection extends StatelessWidget {
  final CustomerEntity customer;

  const _AvatarSection({required this.customer});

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
    final name = customer.name ?? '';
    final initials = _initials(name);
    final avatarColor = _avatarColor(name);
    final group = customer.group ?? '';

    return Center(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: avatarColor.withValues(alpha: tc.isDark ? 0.25 : 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: avatarColor,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: tc.ink,
            ),
          ),
          if (group.isNotEmpty) ...[
            const SizedBox(height: 8),
            _GroupBadge(group: group),
          ],
        ],
      ),
    );
  }
}

// ─── Stat cards ───────────────────────────────────────────────────────────────

class _StatCards extends StatelessWidget {
  final CustomerEntity customer;

  const _StatCards({required this.customer});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final creditLimit = double.tryParse(customer.creditLimit ?? '0') ?? 0;
    final dueAmount = double.tryParse(customer.dueAmount ?? '0') ?? 0;
    final loyaltyPoints = double.tryParse(customer.loyaltyPoints ?? '0') ?? 0;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: _fmt(creditLimit),
            label: t.creditLimit,
            valueColor: tc.ink,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: _fmt(dueAmount),
            label: t.dueAmount,
            valueColor: dueAmount > 0 ? tc.amberInk : tc.ink,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: _fmt(loyaltyPoints),
            label: t.loyaltyPoints,
            valueColor: loyaltyPoints > 0 ? tc.emInk : tc.ink,
          ),
        ),
      ],
    );
  }

  String _fmt(double v) {
    final abs = v.abs();
    final s = abs == abs.truncateToDouble()
        ? '${abs.toInt()}.00'
        : abs.toStringAsFixed(2);
    return v < 0 ? '-$s' : s;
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
        border: Border.all(color: tc.line, width: 1),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A101214), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(
              color: Color(0x09101214), blurRadius: 22, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: tc.ink3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Contact card ─────────────────────────────────────────────────────────────

class _ContactCard extends StatelessWidget {
  final CustomerEntity customer;

  const _ContactCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line, width: 1),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A101214), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(
              color: Color(0x09101214), blurRadius: 22, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          _ContactRow(
            icon: Icons.phone_outlined,
            label: t.phone,
            value: customer.phone ?? '—',
            isFirst: true,
          ),
          Divider(color: tc.line2, height: 1, thickness: 1,
              indent: 52, endIndent: 0),
          _ContactRow(
            icon: Icons.email_outlined,
            label: t.email,
            value: customer.email ?? '—',
          ),
          if ((customer.memberSince ?? '').isNotEmpty) ...[
            Divider(color: tc.line2, height: 1, thickness: 1,
                indent: 52, endIndent: 0),
            _ContactRow(
              icon: Icons.calendar_today_outlined,
              label: t.memberSince,
              value: customer.memberSince ?? '—',
            ),
          ],
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isFirst;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isFirst = false,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: tc.iconSq,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: tc.ink2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: tc.ph,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: tc.ink,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Notes card ───────────────────────────────────────────────────────────────

class _NotesCard extends StatelessWidget {
  final CustomerEntity customer;

  const _NotesCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tc.surface,
        border: Border.all(color: tc.line, width: 1),
        borderRadius: BorderRadius.circular(AppRadius.tile),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A101214), blurRadius: 2, offset: Offset(0, 1)),
          BoxShadow(
              color: Color(0x09101214), blurRadius: 22, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.notes,
            style: AppText.label.copyWith(color: tc.ph),
          ),
          const SizedBox(height: 10),
          Text(
            customer.notes ?? '',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: tc.ink2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Edit CTA ─────────────────────────────────────────────────────────────────

class _EditCTA extends StatelessWidget {
  final CustomerEntity customer;

  const _EditCTA({required this.customer});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter, 12, AppSpacing.gutter, bottomPad + 12),
      decoration: BoxDecoration(
        color: tc.bg,
        border: Border(top: BorderSide(color: tc.line, width: 1)),
      ),
      child: AppFormSubmitButton(
        text: t.editCustomer,
        onPressed: () => _openEdit(context),
      ),
    );
  }

  void _openEdit(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final provider = context.read<CustomerProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ChangeNotifierProvider.value(
        value: provider,
        child: UpdateCustomerSheet(customer: customer),
      ),
    );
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
        ? 'Vip member'
        : lower == 'wholesale'
            ? 'Wholesale'
            : 'Retail';

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 10),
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

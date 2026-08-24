import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';

class ProductUploadPlaceholder extends StatelessWidget {
  final ThemeColor tc;
  const ProductUploadPlaceholder({super.key, required this.tc});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_outlined, size: 26, color: tc.ink3),
        const SizedBox(height: 8),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: tc.ink3,
            ),
            children: [
              TextSpan(text: '${t.tapToUpload} · '),
              TextSpan(
                text: t.chooseFile,
                style: TextStyle(
                  color: tc.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProductSectionDivider extends StatelessWidget {
  final String label;
  final ThemeColor tc;
  const ProductSectionDivider({super.key, required this.label, required this.tc});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: tc.accent,
          ),
        ),
        const SizedBox(height: 2),
        Divider(color: tc.line2, height: 1, thickness: 1),
      ],
    );
  }
}

class ProductPickerField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final String? value;
  final String hint;
  final String? Function(String?)? validator;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const ProductPickerField({
    super.key,
    required this.label,
    this.isRequired = false,
    this.value,
    required this.hint,
    this.validator,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final hasValue = value != null && value!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: tc.ink,
              ),
            ),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: tc.redInk,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        FormField<String>(
          validator: validator,
          builder: (state) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: onTap,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: tc.fieldBg,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                    border: Border.all(
                      color: state.hasError ? tc.redInk : tc.line,
                      width: state.hasError ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          hasValue ? value! : hint,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: hasValue ? tc.ink : tc.ph,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasValue)
                        GestureDetector(
                          onTap: onClear,
                          child: Icon(Icons.close_rounded,
                              size: 16, color: tc.ink3),
                        )
                      else
                        Icon(Icons.keyboard_arrow_down_rounded,
                            size: 20, color: tc.ink3),
                    ],
                  ),
                ),
              ),
              if (state.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 14),
                  child: Text(
                    state.errorText!,
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: tc.redInk),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProductPickerItem {
  final int id;
  final String name;
  const ProductPickerItem(this.id, this.name);
}

class ProductItemPickerSheet extends StatefulWidget {
  final String title;
  final List<ProductPickerItem> items;
  final int? selectedId;
  final bool allowNone;
  final String noneLabel;
  final void Function(int id, String name) onSelected;
  final VoidCallback? onNone;

  const ProductItemPickerSheet({
    super.key,
    required this.title,
    required this.items,
    this.selectedId,
    this.allowNone = false,
    this.noneLabel = 'None',
    required this.onSelected,
    this.onNone,
  });

  @override
  State<ProductItemPickerSheet> createState() => _ProductItemPickerSheetState();
}

class _ProductItemPickerSheetState extends State<ProductItemPickerSheet> {
  final _searchCtrl = TextEditingController();
  List<ProductPickerItem> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text.toLowerCase();
      setState(() {
        _filtered = q.isEmpty
            ? widget.items
            : widget.items
                .where((i) => i.name.toLowerCase().contains(q))
                .toList();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75),
      child: Column(
        children: [
          Center(
            child: Container(
              width: 38,
              height: 5,
              margin: const EdgeInsets.only(top: 10, bottom: 14),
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
                AppSpacing.gutter, 0, AppSpacing.gutter, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: tc.ink,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                        color: tc.iconSq, shape: BoxShape.circle),
                    child: Icon(Icons.close_rounded, size: 16, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, 10),
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                color: tc.fieldBg,
                border: Border.all(color: tc.line),
                borderRadius: BorderRadius.circular(AppRadius.field),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(Icons.search, size: 18, color: tc.ph),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: t.search,
                        hintStyle: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            color: tc.ph),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: tc.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(color: tc.line, height: 1),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.only(bottom: bottomPad + 12),
              itemCount: _filtered.length + (widget.allowNone ? 1 : 0),
              itemBuilder: (_, i) {
                if (widget.allowNone && i == 0) {
                  final selected = widget.selectedId == null;
                  return ProductPickerRow(
                    label: widget.noneLabel,
                    selected: selected,
                    tc: tc,
                    onTap: () {
                      widget.onNone?.call();
                      Navigator.pop(context);
                    },
                  );
                }
                final item = _filtered[widget.allowNone ? i - 1 : i];
                final selected = item.id == widget.selectedId;
                return ProductPickerRow(
                  label: item.name,
                  selected: selected,
                  tc: tc,
                  onTap: () {
                    widget.onSelected(item.id, item.name);
                    Navigator.pop(context);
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

class ProductPickerRow extends StatelessWidget {
  final String label;
  final bool selected;
  final ThemeColor tc;
  final VoidCallback onTap;

  const ProductPickerRow({
    super.key,
    required this.label,
    required this.selected,
    required this.tc,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutter, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: selected ? tc.accent : tc.ink,
                ),
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? tc.accent : tc.line,
                  width: selected ? 6 : 1.5,
                ),
                color: selected ? tc.accent : Colors.transparent,
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration productInputDecoration(BuildContext context, {String? hint}) {
  final tc = ThemeColor.instance..update(context);
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, color: tc.ph),
    filled: true,
    fillColor: tc.fieldBg,
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: tc.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: tc.accent, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: tc.redInk),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: tc.redInk, width: 1.5),
    ),
  );
}

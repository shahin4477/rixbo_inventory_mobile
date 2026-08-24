import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_search_field.dart';
import 'category_model.dart';

/// Bottom-sheet picker for selecting a parent category.
/// Pass [excludeId] in edit mode to prevent a category from selecting itself.
class CategoryPickerSheet extends StatefulWidget {
  final List<CategoryEntity> categories;
  final int? selectedId;
  final int? excludeId;
  final void Function(int? id, String? name) onSelected;

  const CategoryPickerSheet({
    super.key,
    required this.categories,
    required this.onSelected,
    this.selectedId,
    this.excludeId,
  });

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> {
  final _searchCtrl = TextEditingController();
  List<CategoryEntity> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = _buildList('');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CategoryEntity> _buildList(String query) {
    return widget.categories.where((c) {
      if (c.syncStatus == 'deleted') return false;
      if (c.id == widget.excludeId) return false;
      if (query.isEmpty) return true;
      return c.name?.toLowerCase().contains(query.toLowerCase()) == true;
    }).toList();
  }

  void _onSearch(String v) {
    setState(() => _filtered = _buildList(v));
  }

  void _select(int? id, String? name) {
    widget.onSelected(id, name);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final keyboardPad = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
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
          // Title
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.s14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    t.selectParentCategory,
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
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tc.iconSq,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close_rounded, size: 18, color: tc.ink2),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: tc.line, height: 1, thickness: 1),
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter, AppSpacing.s16, AppSpacing.gutter, 8),
            child: CustomSearchField(
              height: 46,
              hintText: t.search,
              controller: _searchCtrl,
              onChanged: _onSearch,
            ),
          ),
          // List
          Flexible(
            child: ListView.builder(
              padding: EdgeInsets.only(
                top: 4,
                bottom: keyboardPad + bottomPad + 16,
              ),
              itemCount: _filtered.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  // "None" option
                  final isSelected = widget.selectedId == null;
                  return _PickerRow(
                    label: t.noneTopLevel,
                    isSelected: isSelected,
                    isNone: true,
                    onTap: () => _select(null, null),
                  );
                }
                final cat = _filtered[i - 1];
                final isSelected = cat.id == widget.selectedId;
                return _PickerRow(
                  label: cat.name ?? '',
                  subtitle: cat.parentName != null ? '↳ ${cat.parentName}' : null,
                  isSelected: isSelected,
                  onTap: () => _select(cat.id, cat.name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool isSelected;
  final bool isNone;
  final VoidCallback onTap;

  const _PickerRow({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.subtitle,
    this.isNone = false,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutter, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isNone
                    ? tc.iconSq
                    : tc.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isNone ? Icons.block_rounded : Icons.folder_outlined,
                size: 18,
                color: isNone ? tc.ink3 : tc.accent,
              ),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isNone ? tc.ink3 : tc.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppText.meta.copyWith(color: tc.ink3),
                    ),
                  ],
                ],
              ),
            ),
            // Radio circle
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? tc.accent : tc.line,
                  width: isSelected ? 6 : 1.5,
                ),
                color: tc.surface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tappable field that mimics a form input for selecting a parent category.
class ParentCategoryField extends StatelessWidget {
  final String? parentName;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const ParentCategoryField({
    super.key,
    required this.onTap,
    required this.onClear,
    this.parentName,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;
    final hasParent = parentName != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.parentCategory,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: tc.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: tc.fieldBg,
              borderRadius: BorderRadius.circular(AppRadius.field),
              border: Border.all(color: tc.line),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.folder_outlined,
                  size: 18,
                  color: hasParent ? tc.accent : tc.ph,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hasParent ? parentName! : t.noneTopLevel,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: hasParent ? tc.ink : tc.ph,
                    ),
                  ),
                ),
                if (hasParent)
                  GestureDetector(
                    onTap: onClear,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Icon(Icons.close_rounded,
                          size: 18, color: tc.ink3),
                    ),
                  )
                else
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 20, color: tc.ink3),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'category_model.dart';
import 'category_picker_sheet.dart';
import 'category_provider.dart';

class UpdateCategorySheet extends StatefulWidget {
  final CategoryEntity category;

  const UpdateCategorySheet({super.key, required this.category});

  @override
  State<UpdateCategorySheet> createState() => _UpdateCategorySheetState();
}

class _UpdateCategorySheetState extends State<UpdateCategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;

  int? _parentId;
  String? _parentName;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    _nameCtrl = TextEditingController(text: c.name ?? '');
    _descCtrl = TextEditingController(text: c.description ?? '');
    _parentId = c.parentId;
    _parentName = c.parentName;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<CategoryProvider>().updateCategory(
            category: widget.category,
            name: _nameCtrl.text.trim(),
            parentId: _parentId,
            parentName: _parentName,
            description: _descCtrl.text.trim().isEmpty
                ? null
                : _descCtrl.text.trim(),
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openParentPicker() {
    final tc = ThemeColor.instance..update(context);
    final categories = context.read<CategoryProvider>().categories;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => CategoryPickerSheet(
        categories: categories,
        selectedId: _parentId,
        excludeId: widget.category.id,
        onSelected: (id, name) {
          setState(() {
            _parentId = id;
            _parentName = name;
          });
        },
      ),
    );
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
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppFormSheetHeader(t.editCategory),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.s16,
                  AppSpacing.gutter,
                  keyboardPad + bottomPad + AppSpacing.s20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppFormField(
                      label: t.categoryName,
                      isRequired: true,
                      controller: _nameCtrl,
                      hint: t.enterCategoryName,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? t.pleaseEnterACategoryName
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    ParentCategoryField(
                      parentName: _parentName,
                      onTap: _openParentPicker,
                      onClear: () =>
                          setState(() {
                            _parentId = null;
                            _parentName = null;
                          }),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.description,
                      controller: _descCtrl,
                      hint: t.enterDescription,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    AppFormSubmitButton(
                      text: t.update,
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _save,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

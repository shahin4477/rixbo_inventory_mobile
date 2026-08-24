import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'unit_model.dart';
import 'unit_provider.dart';

class UpdateUnitSheet extends StatefulWidget {
  final UnitEntity unit;

  const UpdateUnitSheet({super.key, required this.unit});

  @override
  State<UpdateUnitSheet> createState() => _UpdateUnitSheetState();
}

class _UpdateUnitSheetState extends State<UpdateUnitSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _shortNameCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.unit.name ?? '');
    _shortNameCtrl = TextEditingController(text: widget.unit.shortName ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shortNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<UnitProvider>().updateUnit(
            unit: widget.unit,
            name: _nameCtrl.text.trim(),
            shortName: _shortNameCtrl.text.trim(),
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
            AppFormSheetHeader(t.editUnit),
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
                      label: t.unitName,
                      isRequired: true,
                      controller: _nameCtrl,
                      hint: t.enterUnitName,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? t.pleaseEnterUnitName
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.shortName,
                      isRequired: true,
                      controller: _shortNameCtrl,
                      hint: t.enterShortName,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? t.pleaseEnterShortName
                          : null,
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

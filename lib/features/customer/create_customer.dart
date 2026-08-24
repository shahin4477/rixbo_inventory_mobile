import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'customer_provider.dart';

class CreateCustomerSheet extends StatefulWidget {
  const CreateCustomerSheet({super.key});

  @override
  State<CreateCustomerSheet> createState() => _CreateCustomerSheetState();
}

class _CreateCustomerSheetState extends State<CreateCustomerSheet> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _creditLimitCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _group = 'retail';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _creditLimitCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<CustomerProvider>().addCustomer(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        group: _group,
        creditLimit: _creditLimitCtrl.text.trim().isEmpty
            ? '0'
            : _creditLimitCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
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

      final groupItems = <DropdownMenuItem<String>>[
        DropdownMenuItem<String>(
          value: 'vip',
          child: Text(t.vip),
        ),
        DropdownMenuItem<String>(
          value: 'retail',
          child: Text(t.retail),
        ),
        DropdownMenuItem<String>(
          value: 'wholesale',
          child: Text(t.wholesale),
        ),
      ];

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
            AppFormSheetHeader(t.addCustomer),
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
                      label: t.name,
                      isRequired: true,
                      controller: _nameCtrl,
                      hint: t.name,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? t.nameIsRequired
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: t.phone,
                        isRequired: true,
                        controller: _phoneCtrl,
                        hint: t.phoneNumber,
                        keyboardType: TextInputType.phone,
                        validator: (v) => v == null || v.trim().isEmpty
                            ? t.phoneIsRequired
                            : null,
                      ),
                      right: AppFormField(
                        label: t.email,
                        controller: _emailCtrl,
                        hint: t.emailAddress,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormDropdown<String>(
                      label: t.customerGroup,
                      isRequired: true,
                      value: _group,
                      items: groupItems,
                      onChanged: (v) {
                        if (v != null) setState(() => _group = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.creditLimit,
                      controller: _creditLimitCtrl,
                      hint: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.notes,
                      controller: _notesCtrl,
                      hint: t.internalNotes,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    AppFormSubmitButton(
                      text: t.submit,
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



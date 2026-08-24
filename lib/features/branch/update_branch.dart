import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'branch_model.dart';
import 'branch_provider.dart';

class UpdateBranchSheet extends StatefulWidget {
  final BranchEntity branch;

  const UpdateBranchSheet({super.key, required this.branch});

  @override
  State<UpdateBranchSheet> createState() => _UpdateBranchSheetState();
}

class _UpdateBranchSheetState extends State<UpdateBranchSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _areaCtrl;

  late String _status;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.branch.name ?? '');
    _codeCtrl = TextEditingController(text: widget.branch.code ?? '');
    _phoneCtrl = TextEditingController(text: widget.branch.phone ?? '');
    _emailCtrl = TextEditingController(text: widget.branch.email ?? '');
    _addressCtrl = TextEditingController(text: widget.branch.address ?? '');
    _cityCtrl = TextEditingController(text: widget.branch.city ?? '');
    _areaCtrl = TextEditingController(text: widget.branch.area ?? '');
    _status = widget.branch.status;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _areaCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<BranchProvider>().updateBranch(
            branch: widget.branch,
            name: _nameCtrl.text.trim(),
            code: _codeCtrl.text.trim().isEmpty ? null : _codeCtrl.text.trim(),
            phone: _phoneCtrl.text.trim().isEmpty
                ? null
                : _phoneCtrl.text.trim(),
            email: _emailCtrl.text.trim().isEmpty
                ? null
                : _emailCtrl.text.trim(),
            address: _addressCtrl.text.trim().isEmpty
                ? null
                : _addressCtrl.text.trim(),
            city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
            area: _areaCtrl.text.trim().isEmpty ? null : _areaCtrl.text.trim(),
            status: _status,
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
            AppFormSheetHeader(t.editBranch),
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
                      label: t.branchName,
                      isRequired: true,
                      controller: _nameCtrl,
                      hint: t.enterBranchName,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? t.pleaseEnterBranchName
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.branchCode,
                      controller: _codeCtrl,
                      hint: t.enterBranchCode,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.phone,
                      controller: _phoneCtrl,
                      hint: t.phoneNumber,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.email,
                      controller: _emailCtrl,
                      hint: t.emailAddress,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: t.address,
                      controller: _addressCtrl,
                      hint: t.address,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Row(
                      children: [
                        Expanded(
                          child: AppFormField(
                            label: t.city,
                            controller: _cityCtrl,
                            hint: t.enterCity,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: AppFormField(
                            label: t.area,
                            controller: _areaCtrl,
                            hint: t.enterArea,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormDropdown<String>(
                      label: t.status,
                      isRequired: true,
                      value: _status,
                      hint: t.selectStatus,
                      items: [
                        DropdownMenuItem(
                          value: 'active',
                          child: Text(t.active),
                        ),
                        DropdownMenuItem(
                          value: 'inactive',
                          child: Text(t.inactive),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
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


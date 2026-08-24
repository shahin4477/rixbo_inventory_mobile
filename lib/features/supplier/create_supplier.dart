import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'supplier_provider.dart';

class CreateSupplierSheet extends StatefulWidget {
  const CreateSupplierSheet({super.key});

  @override
  State<CreateSupplierSheet> createState() => _CreateSupplierSheetState();
}

class _CreateSupplierSheetState extends State<CreateSupplierSheet> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _openingBalCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _paymentTerms;
  String _status = 'active';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _companyCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _openingBalCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<SupplierProvider>().addSupplier(
        name: _nameCtrl.text.trim(),
        companyName: _companyCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        status: _status,
        openingBalance: _openingBalCtrl.text.trim().isEmpty
            ? '0'
            : _openingBalCtrl.text.trim(),
        currentBalance: _openingBalCtrl.text.trim().isEmpty
            ? '0'
            : _openingBalCtrl.text.trim(),
        paymentTerms: _paymentTerms,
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
            const AppFormSheetHeader('Add supplier'),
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
                      label: 'Supplier name',
                      isRequired: true,
                      controller: _nameCtrl,
                      hint: 'e.g. Rahman Traders',
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Name is required'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: 'Company name',
                      controller: _companyCtrl,
                      hint: 'Legal / trading name',
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: 'Phone',
                        controller: _phoneCtrl,
                        hint: 'Number',
                        keyboardType: TextInputType.phone,
                      ),
                      right: AppFormField(
                        label: 'Email',
                        controller: _emailCtrl,
                        hint: 'Address',
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: 'Address',
                      controller: _addressCtrl,
                      hint: 'Full address',
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormTwoColumnRow(
                      left: AppFormDropdown<String>(
                        label: 'Payment terms',
                        value: _paymentTerms,
                        hint: 'Select',
                        items: _paymentTermsItems,
                        onChanged: (v) => setState(() => _paymentTerms = v),
                      ),
                      right: AppFormDropdown<String>(
                        label: 'Status',
                        isRequired: true,
                        value: _status,
                        items: _statusItems,
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: 'Opening balance',
                      controller: _openingBalCtrl,
                      hint: '0',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^-?\d*\.?\d*'),
                        ),
                      ],
                    ),
                    const AppFormHelperText(
                      'Positive = you owe supplier · Negative = supplier owes you.',
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    AppFormField(
                      label: 'Notes',
                      controller: _notesCtrl,
                      hint: 'Internal notes about this supplier',
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.s20),
                    AppFormSubmitButton(
                      text: 'Create supplier',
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

const _paymentTermsItems = [
  DropdownMenuItem(value: 'net_7', child: Text('Net 7')),
  DropdownMenuItem(value: 'net_15', child: Text('Net 15')),
  DropdownMenuItem(value: 'net_30', child: Text('Net 30')),
  DropdownMenuItem(value: 'net_60', child: Text('Net 60')),
  DropdownMenuItem(value: 'advance', child: Text('Advance')),
  DropdownMenuItem(value: 'cod', child: Text('Cash on delivery')),
];

const _statusItems = [
  DropdownMenuItem(value: 'active', child: Text('Active')),
  DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
];

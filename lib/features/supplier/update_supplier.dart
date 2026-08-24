import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import 'supplier_model.dart';
import 'supplier_provider.dart';

class UpdateSupplierSheet extends StatefulWidget {
  final SupplierEntity supplier;

  const UpdateSupplierSheet({super.key, required this.supplier});

  @override
  State<UpdateSupplierSheet> createState() => _UpdateSupplierSheetState();
}

class _UpdateSupplierSheetState extends State<UpdateSupplierSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _openingBalCtrl;
  late final TextEditingController _notesCtrl;

  late String? _paymentTerms;
  late String _status;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    _nameCtrl = TextEditingController(text: s.name ?? '');
    _companyCtrl = TextEditingController(text: s.companyName ?? '');
    _phoneCtrl = TextEditingController(text: s.phone ?? '');
    _emailCtrl = TextEditingController(text: s.email ?? '');
    _addressCtrl = TextEditingController(text: s.address ?? '');
    _openingBalCtrl = TextEditingController(text: s.openingBalance ?? '');
    _notesCtrl = TextEditingController(text: s.notes ?? '');
    _paymentTerms = s.paymentTerms;
    _status = (s.status == 'active') ? 'active' : 'inactive';
  }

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
      await context.read<SupplierProvider>().updateSupplier(
            supplier: widget.supplier,
            name: _nameCtrl.text.trim(),
            companyName: _companyCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            address: _addressCtrl.text.trim(),
            status: _status,
            openingBalance: _openingBalCtrl.text.trim().isEmpty
                ? '0'
                : _openingBalCtrl.text.trim(),
            currentBalance: widget.supplier.currentBalance ?? '0',
            paymentTerms: _paymentTerms,
            notes: _notesCtrl.text.trim().isEmpty
                ? null
                : _notesCtrl.text.trim(),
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
            const AppFormSheetHeader('Edit supplier'),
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
                      text: 'Update',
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

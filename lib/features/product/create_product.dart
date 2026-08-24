import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/form_widgets.dart';
import '../brand/brand_provider.dart';
import '../category/category_provider.dart';
import '../unit/unit_provider.dart';
import 'product_form_helpers.dart';
import 'product_model.dart';
import 'product_provider.dart';

class CreateProductSheet extends StatefulWidget {
  const CreateProductSheet({super.key});

  @override
  State<CreateProductSheet> createState() => _CreateProductSheetState();
}

class _CreateProductSheetState extends State<CreateProductSheet> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _skuCtrl = TextEditingController();
  final _barcodeCtrl = TextEditingController();
  final _costPriceCtrl = TextEditingController();
  final _retailPriceCtrl = TextEditingController();
  final _wholesalePriceCtrl = TextEditingController();
  final _vipPriceCtrl = TextEditingController();
  final _taxRateCtrl = TextEditingController();
  final _openingStockCtrl = TextEditingController(text: '0');
  final _openingValueCtrl = TextEditingController();
  final _minStockCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  int? _categoryId;
  String? _categoryName;
  int? _brandId;
  String? _brandName;
  int? _unitId;
  String? _unitName;
  String _taxType = 'inclusive';
  String _status = 'active';
  bool _isSaving = false;
  XFile? _imageFile;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
    );
    if (picked != null && mounted) setState(() => _imageFile = picked);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _barcodeCtrl.dispose();
    _costPriceCtrl.dispose();
    _retailPriceCtrl.dispose();
    _wholesalePriceCtrl.dispose();
    _vipPriceCtrl.dispose();
    _taxRateCtrl.dispose();
    _openingStockCtrl.dispose();
    _openingValueCtrl.dispose();
    _minStockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final entity = ProductEntity(
        name: _nameCtrl.text.trim(),
        sku: _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim(),
        barcode: _barcodeCtrl.text.trim().isEmpty
            ? null
            : _barcodeCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty
            ? null
            : _descCtrl.text.trim(),
        categoryId: _categoryId,
        categoryName: _categoryName,
        brandId: _brandId,
        brandName: _brandName,
        unitId: _unitId,
        unitName: _unitName,
        costPrice: double.tryParse(_costPriceCtrl.text),
        retailPrice: double.tryParse(_retailPriceCtrl.text),
        wholesalePrice: _wholesalePriceCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(_wholesalePriceCtrl.text),
        vipPrice: _vipPriceCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(_vipPriceCtrl.text),
        taxRate: double.tryParse(_taxRateCtrl.text) ?? 0,
        taxType: _taxType,
        openingStock: int.tryParse(_openingStockCtrl.text) ?? 0,
        openingValue: _openingValueCtrl.text.trim().isEmpty
            ? null
            : double.tryParse(_openingValueCtrl.text),
        minStockLevel: _minStockCtrl.text.trim().isEmpty
            ? null
            : int.tryParse(_minStockCtrl.text),
        status: _status,
        isSynced: false,
        syncStatus: 'created',
      );
      if (_imageFile != null) {
        await context.read<ProductProvider>().addProductWithImage(
            entity, File(_imageFile!.path));
      } else {
        await context.read<ProductProvider>().addProduct(entity);
      }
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
            top: Radius.circular(AppRadius.sheet)),
      ),
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.94),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppFormSheetHeader(t.addProduct),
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
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? t.nameIsRequired : null,
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: t.sku,
                        isRequired: true,
                        controller: _skuCtrl,
                        hint: 'PROD-001',
                        keyboardType: TextInputType.text,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? t.skuIsRequired : null,
                      ),
                      right: AppFormField(
                        label: t.barcode,
                        controller: _barcodeCtrl,
                        hint: t.scan,
                        suffixIcon: Icon(Icons.barcode_reader,
                            size: 18, color: tc.ink3),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    ProductPickerField(
                      label: t.category,
                      isRequired: true,
                      value: _categoryName,
                      hint: t.selectCategory,
                      validator: (_) =>
                          _categoryId == null ? t.pleaseSelectACategory : null,
                      onTap: _openCategoryPicker,
                      onClear: () => setState(() {
                        _categoryId = null;
                        _categoryName = null;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    AppFormTwoColumnRow(
                      left: ProductPickerField(
                        label: t.brand,
                        value: _brandName,
                        hint: t.noBrand,
                        onTap: _openBrandPicker,
                        onClear: () => setState(() {
                          _brandId = null;
                          _brandName = null;
                        }),
                      ),
                      right: ProductPickerField(
                        label: t.unit,
                        isRequired: true,
                        value: _unitName,
                        hint: t.selectUnit,
                        validator: (_) =>
                            _unitId == null ? t.pleaseSelectUnit : null,
                        onTap: _openUnitPicker,
                        onClear: () => setState(() {
                          _unitId = null;
                          _unitName = null;
                        }),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s20),

                    ProductSectionDivider(label: t.pricing, tc: tc),
                    const SizedBox(height: AppSpacing.s14),

                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: t.costPrice,
                        isRequired: true,
                        controller: _costPriceCtrl,
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                        validator: (v) => v == null || v.trim().isEmpty
                            ? t.required
                            : null,
                      ),
                      right: AppFormField(
                        label: t.retailPrice,
                        isRequired: true,
                        controller: _retailPriceCtrl,
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                        validator: (v) => v == null || v.trim().isEmpty
                            ? t.required
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),

                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: t.wholesalePrice,
                        controller: _wholesalePriceCtrl,
                        hint: t.empty,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                      ),
                      right: AppFormField(
                        label: t.vipPrice,
                        controller: _vipPriceCtrl,
                        hint: t.empty,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),

                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: '${t.taxRate} (%)',
                        controller: _taxRateCtrl,
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                      ),
                      right: AppFormDropdown<String>(
                        label: t.taxType,
                        value: _taxType,
                        items: const [
                          DropdownMenuItem(
                              value: 'inclusive', child: Text('Inclusive')),
                          DropdownMenuItem(
                              value: 'exclusive', child: Text('Exclusive')),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _taxType = v);
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s20),

                    ProductSectionDivider(label: t.stock, tc: tc),
                    const SizedBox(height: AppSpacing.s14),

                    AppFormTwoColumnRow(
                      left: AppFormField(
                        label: t.openingStock,
                        controller: _openingStockCtrl,
                        hint: '0',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                      ),
                      right: AppFormField(
                        label: t.openingValue,
                        controller: _openingValueCtrl,
                        hint: '0',
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'))
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              t.minStockLevel,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: tc.ink,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '(${t.alertThreshold})',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: tc.amberInk,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _minStockCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: tc.ink,
                          ),
                          decoration:
                              productInputDecoration(context, hint: '0'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),

                    AppFormDropdown<String>(
                      label: t.status,
                      value: _status,
                      items: const [
                        DropdownMenuItem(
                            value: 'active', child: Text('Active')),
                        DropdownMenuItem(
                            value: 'inactive', child: Text('Inactive')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _status = v);
                      },
                    ),
                    const SizedBox(height: AppSpacing.s12),

                    AppFormField(
                      label: t.description,
                      controller: _descCtrl,
                      hint: t.description,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    Text(
                      t.productImage,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tc.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 110,
                        decoration: BoxDecoration(
                          color: tc.fieldBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.field),
                          border: Border.all(color: tc.line),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _imageFile != null
                            ? Image.file(
                                File(_imageFile!.path),
                                width: double.infinity,
                                fit: BoxFit.cover,
                              )
                            : ProductUploadPlaceholder(tc: tc),
                      ),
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

  void _openCategoryPicker() {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final cats = context.read<CategoryProvider>().categories;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ProductItemPickerSheet(
        title: t.selectCategory,
        items: cats.map((c) => ProductPickerItem(c.id!, c.name ?? '')).toList(),
        selectedId: _categoryId,
        onSelected: (id, name) => setState(() {
          _categoryId = id;
          _categoryName = name;
        }),
      ),
    );
  }

  void _openBrandPicker() {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final brands = context.read<BrandProvider>().brands;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ProductItemPickerSheet(
        title: t.selectBrand,
        items:
            brands.map((b) => ProductPickerItem(b.id!, b.name ?? '')).toList(),
        selectedId: _brandId,
        allowNone: true,
        noneLabel: t.noBrand,
        onSelected: (id, name) => setState(() {
          _brandId = id;
          _brandName = name;
        }),
        onNone: () => setState(() {
          _brandId = null;
          _brandName = null;
        }),
      ),
    );
  }

  void _openUnitPicker() {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;

    final units = context.read<UnitProvider>().units;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tc.sheetBarrierColor,
      builder: (_) => ProductItemPickerSheet(
        title: t.selectUnit,
        items:
            units.map((u) => ProductPickerItem(u.id!, u.name ?? '')).toList(),
        selectedId: _unitId,
        onSelected: (id, name) => setState(() {
          _unitId = id;
          _unitName = name;
        }),
      ),
    );
  }
}

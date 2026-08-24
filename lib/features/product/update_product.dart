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

class UpdateProductSheet extends StatefulWidget {
  final ProductEntity product;
  const UpdateProductSheet({super.key, required this.product});

  @override
  State<UpdateProductSheet> createState() => _UpdateProductSheetState();
}

class _UpdateProductSheetState extends State<UpdateProductSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _costPriceCtrl;
  late final TextEditingController _retailPriceCtrl;
  late final TextEditingController _wholesalePriceCtrl;
  late final TextEditingController _vipPriceCtrl;
  late final TextEditingController _taxRateCtrl;
  late final TextEditingController _openingStockCtrl;
  late final TextEditingController _openingValueCtrl;
  late final TextEditingController _minStockCtrl;
  late final TextEditingController _descCtrl;

  late int? _categoryId;
  late String? _categoryName;
  late int? _brandId;
  late String? _brandName;
  late int? _unitId;
  late String? _unitName;
  late String _taxType;
  late String _status;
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
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p.name ?? '');
    _skuCtrl = TextEditingController(text: p.sku ?? '');
    _barcodeCtrl = TextEditingController(text: p.barcode ?? '');
    _costPriceCtrl = TextEditingController(text: _fmtCtrl(p.costPrice));
    _retailPriceCtrl = TextEditingController(text: _fmtCtrl(p.retailPrice));
    _wholesalePriceCtrl =
        TextEditingController(text: _fmtCtrl(p.wholesalePrice));
    _vipPriceCtrl = TextEditingController(text: _fmtCtrl(p.vipPrice));
    _taxRateCtrl = TextEditingController(text: _fmtCtrl(p.taxRate));
    _openingStockCtrl =
        TextEditingController(text: (p.openingStock ?? 0).toString());
    _openingValueCtrl =
        TextEditingController(text: _fmtCtrl(p.openingValue));
    _minStockCtrl = TextEditingController(
        text: p.minStockLevel != null ? p.minStockLevel.toString() : '');
    _descCtrl = TextEditingController(text: p.description ?? '');
    _categoryId = p.categoryId;
    _categoryName = p.categoryName;
    _brandId = p.brandId;
    _brandName = p.brandName;
    _unitId = p.unitId;
    _unitName = p.unitName;
    _taxType = p.taxType ?? 'inclusive';
    _status = p.status;
  }

  String _fmtCtrl(double? v) {
    if (v == null) return '';
    return v == v.truncate() ? v.toInt().toString() : v.toStringAsFixed(2);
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
      final p = widget.product;
      p.name = _nameCtrl.text.trim();
      p.sku = _skuCtrl.text.trim().isEmpty ? null : _skuCtrl.text.trim();
      p.barcode = _barcodeCtrl.text.trim().isEmpty
          ? null
          : _barcodeCtrl.text.trim();
      p.description = _descCtrl.text.trim().isEmpty
          ? null
          : _descCtrl.text.trim();
      p.categoryId = _categoryId;
      p.categoryName = _categoryName;
      p.brandId = _brandId;
      p.brandName = _brandName;
      p.unitId = _unitId;
      p.unitName = _unitName;
      p.costPrice = double.tryParse(_costPriceCtrl.text);
      p.retailPrice = double.tryParse(_retailPriceCtrl.text);
      p.wholesalePrice = _wholesalePriceCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_wholesalePriceCtrl.text);
      p.vipPrice = _vipPriceCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_vipPriceCtrl.text);
      p.taxRate = double.tryParse(_taxRateCtrl.text) ?? 0;
      p.taxType = _taxType;
      p.openingStock = int.tryParse(_openingStockCtrl.text) ?? 0;
      p.openingValue = _openingValueCtrl.text.trim().isEmpty
          ? null
          : double.tryParse(_openingValueCtrl.text);
      p.minStockLevel = _minStockCtrl.text.trim().isEmpty
          ? null
          : int.tryParse(_minStockCtrl.text);
      p.status = _status;
      if (_imageFile != null) {
        await context.read<ProductProvider>().updateProductWithImage(
            p, File(_imageFile!.path));
      } else {
        await context.read<ProductProvider>().updateProduct(p);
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
            AppFormSheetHeader(t.editProduct),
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
                            : (widget.product.image != null &&
                                    widget.product.image!.isNotEmpty)
                                ? Image.network(
                                    widget.product.image!,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (ctx, e, st) =>
                                        ProductUploadPlaceholder(tc: tc),
                                  )
                                : ProductUploadPlaceholder(tc: tc),
                      ),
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

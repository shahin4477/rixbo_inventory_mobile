import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import 'custom_button.dart';

/// Single-line (or multi-line with [maxLines] > 1) labeled text input.
class AppFormField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final Color? color;

  const AppFormField({
    super.key,
    required this.label,
    this.isRequired = false,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
    this.inputFormatters,
    this.suffixIcon,
     this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormLabel(label: label, isRequired: isRequired),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          inputFormatters: inputFormatters,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: tc.ink,
          ),
          decoration: _fieldDecoration(
            context,
            hint: hint,
            ph: tc.ph,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Labeled dropdown form field.
class AppFormDropdown<T> extends StatelessWidget {
  final String label;
  final bool isRequired;
  final T? value;
  final String? hint;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?) onChanged;
  final String? Function(T?)? validator;

  const AppFormDropdown({
    super.key,
    required this.label,
    this.isRequired = false,
    this.value,
    this.hint,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormLabel(label: label, isRequired: isRequired),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          onChanged: onChanged,
          validator: validator,
          isExpanded: true,
          items: items,
          hint: hint != null
              ? Text(
                  hint!,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: tc.ph,
                  ),
                )
              : null,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: tc.ink,
          ),
          dropdownColor: tc.surface,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: tc.ink3, size: 20),
          decoration: _fieldDecoration(context, ph: tc.ph),
        ),
      ],
    );
  }
}

/// Two widgets placed side-by-side with equal width.
class AppFormTwoColumnRow extends StatelessWidget {
  final Widget left;
  final Widget right;
  final double gap;

  const AppFormTwoColumnRow({
    super.key,
    required this.left,
    required this.right,
    this.gap = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        SizedBox(width: gap),
        Expanded(child: right),
      ],
    );
  }
}

/// Small muted helper text rendered below a field.
class AppFormHelperText extends StatelessWidget {
  final String text;

  const AppFormHelperText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: tc.ink3,
        ),
      ),
    );
  }
}

/// Uppercase section label used to group form fields.
class AppFormSectionLabel extends StatelessWidget {
  final String text;

  const AppFormSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(text, style: AppText.label);
}

/// Drag handle + sheet title + circular close (×) button.
/// Place at the very top of a bottom-sheet form.
class AppFormSheetHeader extends StatelessWidget {
  final String title;

  const AppFormSheetHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Drag handle
        Center(
          child: Container(
            width: 38,
            height: 5,
            margin: const EdgeInsets.only(top: 10, bottom: 14),
            decoration: BoxDecoration(
              color: tc.isDark ? const Color(0x33FFFFFF) : const Color(0x22000000),
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
          ),
        ),
        // Title row
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.s16, AppSpacing.s14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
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
      ],
    );
  }
}

/// Full-width accent CTA button for form submission.
class AppFormSubmitButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final VoidCallback? onPressed;

  const AppFormSubmitButton({
    super.key,
    required this.text,
    this.isLoading = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    return CustomButton(
      text: text,
      height: 54,
      width: double.infinity,
      isLoading: isLoading,
      onPressed: onPressed,
      buttonColor: tc.accent,
      splashColor: tc.accent.withValues(alpha: 0.8),
      textColor: Colors.white,
      splashTextColor: Colors.white,
      borderRadius: AppRadius.button,
      fontSize: 16,
      animationDuration: const Duration(milliseconds: 150),
    );
  }
}

// ─── private helpers ──────────────────────────────────────────────────────────

class _FormLabel extends StatelessWidget {
  final String label;
  final bool isRequired;
  final Color? color;

  const _FormLabel({required this.label, required this.isRequired, this.color,});

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
         Text(
          label,
          style: AppText.label.copyWith(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color ?? tc.ink,
          ),
        ),
        if (isRequired)
          Text(
            ' *',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tc.redInk,
            ),
          ),
      ],
    );
  }
}

InputDecoration _fieldDecoration(
  BuildContext context, {
  String? hint,
  Color? ph,
  Widget? suffixIcon,
}) {
  final tc = ThemeColor.instance..update(context);
  final placeholder = ph ?? tc.ph;

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 15, color: placeholder),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: tc.fieldBg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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

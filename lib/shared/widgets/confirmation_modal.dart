import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/theme_color.dart';
import '../../l10n/app_localizations.dart';
import 'custom_button.dart';
import 'custom_gradient_text.dart';
import 'custom_text.dart';
import 'custom_gradient_svg.dart';

Future<void> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String description,
  required String confirmText,
  required Future<void> Function() onConfirm,
  String? cancelText,
  String? iconPath,
  bool isGradient = false,
  bool isSvg = true,
}) {
  final t = AppLocalizations.of(context)!;
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation1, animation2) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curvedValue = Curves.easeOut.transform(animation.value) - 1.0;

      return Transform.translate(
        offset: Offset(0, curvedValue * -200),
        child: Opacity(
          opacity: animation.value,
          child: _ConfirmationDialog(
            title: title,
            description: description,
            confirmText: confirmText,
            cancelText: cancelText ?? t.cancel,
            iconPath: iconPath,
            isGradient: isGradient,
            onConfirm: onConfirm,
          ),
        ),
      );
    },
  );
}

class _ConfirmationDialog extends StatefulWidget {
  final String title;
  final String description;
  final String confirmText;
  final String cancelText;
  final String? iconPath;
  final bool isGradient;
  final Future<void> Function() onConfirm; // async confirm

  const _ConfirmationDialog({
    required this.title,
    required this.description,
    required this.confirmText,
    required this.cancelText,
    required this.onConfirm,
    this.iconPath,
    required this.isGradient,
  });

  @override
  State<_ConfirmationDialog> createState() => _ConfirmationDialogState();
}

class _ConfirmationDialogState extends State<_ConfirmationDialog> {
  bool _isLoading = false;

  Future<void> _handleConfirm() async {
    setState(() => _isLoading = true);
    try {
      await widget.onConfirm();
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clr = ThemeColor.instance;
    clr.update(context);

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: clr.backgroundColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.iconPath != null)
                CircleAvatar(
                  radius: 36,
                  backgroundColor: clr.inventoryIconBackColor,
                  child: widget.iconPath!.endsWith("svg")
                      ? widget.isGradient
                            ? SvgPicture.asset(
                                widget.iconPath!,
                                height: 52,
                                width: 52,
                              )
                            : GradientSvgIcon(
                                assetPath: widget.iconPath!,
                                gradient: clr.mainGradient,
                                height: 52,
                                width: 52,
                              )
                      : Image.asset(widget.iconPath!, height: 52, width: 52),
                ),
              if (widget.iconPath != null) const SizedBox(height: 15),

              // Title
              GradientText(
                gradient: clr.mainGradient,
                text: widget.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),

              // Description
              CustomText(
                widget.description,
                color: clr.textColorh1,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              const SizedBox(height: 20),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      height: 45,
                      buttonColor: clr.backgroundColor,
                      splashColor: clr.borderColor,
                      textColor: clr.textColorh1,
                      splashTextColor: clr.textColorh1,
                      text: widget.cancelText,
                      borderColor: clr.borderColor,
                      fontSize: 14,
                      borderRadius: 8,
                      animationDuration: const Duration(milliseconds: 150),
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomButton(
                      height: 45,
                      buttonColor: clr.textColorh1,
                      splashColor: clr.textColorh1.withOpacity(0.8),
                      textColor: clr.textOpositeColorh1,
                      splashTextColor: clr.textOpositeColorh1,
                      text: widget.confirmText,
                      fontSize: 14,
                      borderRadius: 8,
                      animationDuration: const Duration(milliseconds: 150),
                      isLoading: _isLoading,
                      onPressed: _isLoading ? null : _handleConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

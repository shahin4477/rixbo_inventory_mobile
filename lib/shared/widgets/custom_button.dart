import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'custom_text.dart';

class CustomButton extends StatefulWidget {
  final double? width;
  final double? height;
  final double widthpadding;
  final double heightpadding;
  final Color buttonColor;
  final Color splashColor;
  final Color textColor;
  final Color splashTextColor;
  final String text;
  final double fontSize;
  final double borderRadius;
  final Duration animationDuration;
  final VoidCallback? onPressed;

  final bool isLoading;

  final String? iconPath;
  final double? iconWidth;
  final double? iconHeight;

  final Color borderColor;
  final double borderWidth;

  const CustomButton({
    super.key,
    this.width,
    required this.height,
    this.widthpadding = 0,
    this.heightpadding = 0,
    required this.buttonColor,
    required this.splashColor,
    required this.textColor,
    required this.splashTextColor,
    required this.text,
    required this.fontSize,
    required this.borderRadius,
    required this.animationDuration,
    this.onPressed,
    this.isLoading = false,
    this.iconPath,
    this.iconWidth,
    this.iconHeight,
    this.borderColor = Colors.transparent,
    this.borderWidth = 1,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  void _handleTapDown(_) {
    if (!widget.isLoading && widget.onPressed != null) {
      setState(() => _isPressed = true);
    }
  }

  void _handleTapUp(_) {
    if (!widget.isLoading && widget.onPressed != null) {
      Future.delayed(widget.animationDuration, () {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      });
    }
  }

  void _handleTapCancel() {
    if (!widget.isLoading && widget.onPressed != null) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return GestureDetector(
      onTapDown: isDisabled ? null : _handleTapDown,
      onTapUp: isDisabled ? null : _handleTapUp,
      onTapCancel: isDisabled ? null : _handleTapCancel,
      child: AnimatedContainer(
        duration: widget.animationDuration,
        width: widget.width,
        height: widget.height,
        padding: EdgeInsets.symmetric(
          horizontal: widget.widthpadding,
          vertical: widget.heightpadding,
        ),
        decoration: BoxDecoration(
          color: isDisabled
              ? widget.buttonColor.withOpacity(0.7)
              : (_isPressed ? widget.splashColor : widget.buttonColor),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: widget.borderColor,
            width: widget.borderWidth,
          ),
        ),
        child: Center(
          child: widget.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.iconPath != null) ...[
                      widget.iconPath!.endsWith('.svg')
                          ? SvgPicture.asset(
                              widget.iconPath!,
                              width: widget.iconWidth ?? 20,
                              height: widget.iconHeight ?? 20,
                              colorFilter: ColorFilter.mode(
                                isDisabled
                                    ? widget.textColor.withOpacity(0.5)
                                    : (_isPressed
                                          ? widget.splashTextColor
                                          : widget.textColor),
                                BlendMode.srcIn,
                              ),
                            )
                          : Image.asset(
                              widget.iconPath!,
                              width: widget.iconWidth ?? 20,
                              height: widget.iconHeight ?? 20,
                              color: isDisabled
                                  ? widget.textColor.withOpacity(0.5)
                                  : (_isPressed
                                        ? widget.splashTextColor
                                        : widget.textColor),
                            ),
                      const SizedBox(width: 8),
                    ],
                    CustomText(
                      widget.text,
                      fontWeight: FontWeight.w600,
                      fontSize: widget.fontSize,
                      color: isDisabled
                          ? widget.textColor.withOpacity(0.5)
                          : (_isPressed
                                ? widget.splashTextColor
                                : widget.textColor),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

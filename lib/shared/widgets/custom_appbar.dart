import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_text.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final Color? backgroundColor;
  final Color? textColor;
  final bool centerTitle;

  const CustomAppBar({
    super.key,
    this.title,
    this.showBackButton = true,
    this.onBack,
    this.actions,
    this.backgroundColor,
    this.textColor,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final clr = ThemeColor.instance;
    clr.update(context);

    final effectiveBackgroundColor = backgroundColor ?? clr.backgroundColor;
    final effectiveTextColor = textColor ?? clr.textColorh1;

    return Container(
      color: effectiveBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: kToolbarHeight,
          child: Row(
            // alignment: Alignment.center,
            children: [
              // Back Button (left)
              if (showBackButton)
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: onBack ?? () => Navigator.of(context).pop(),
                    child: SvgPicture.asset(
                      "assets/icons/angle-left.svg",
                      height: 24,
                      width: 24,
                      color: effectiveTextColor,
                    ),
                  ),
                ),
              if (title != null) const SizedBox(width: 8),
              // Title (centered or left aligned)
              Align(
                alignment: centerTitle
                    ? Alignment.center
                    : Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: centerTitle && showBackButton ? 32 : 0,
                  ),
                  child: CustomText(
                    title ?? '',
                    color: effectiveTextColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Actions (right)
              const Spacer(),
              if (actions != null && actions!.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: actions!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

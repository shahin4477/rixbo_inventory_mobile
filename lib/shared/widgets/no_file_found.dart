import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class NoDataFoundWidget extends StatelessWidget {
  final String svgAssetPath;
  final String? message;
  final String? submessage;
  final String? buttonText;
  final String? iconPath;
  final VoidCallback? onButtonPressed;
  final double iconSize;
  final TextStyle? messageTextStyle;
  final TextStyle? submessageTextStyle;

  const NoDataFoundWidget({
    super.key,
    required this.svgAssetPath,
    required this.message,
    this.submessage,
    this.buttonText,
    this.onButtonPressed,
    this.iconSize = 120,
    this.messageTextStyle,
    this.submessageTextStyle,
    this.iconPath,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultTextStyle = TextStyle(
      fontSize: 16,
      color: isDark ? Colors.white70 : Colors.black54,
      fontWeight: FontWeight.w500,
    );

    return Scaffold(
      // backgroundColor: isDark ? blackColor : whiteColor,
      body: Center(
        child: SizedBox(
          height: 400,
          width: 400,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              svgAssetPath.toLowerCase().endsWith('.svg')
                  ? SvgPicture.asset(
                      svgAssetPath,
                      height: iconSize,
                      width: iconSize,
                    )
                  : Image.asset(
                      svgAssetPath,
                      height: iconSize,
                      width: iconSize,
                    ),
              const SizedBox(height: 32),
              Text(
                message!,
                style: messageTextStyle ?? defaultTextStyle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                submessage ?? "",
                style: submessageTextStyle ?? defaultTextStyle,
                textAlign: TextAlign.center,
              ),
             
             
              ],
            
          ),
        ),
      ),
    );
  }
}

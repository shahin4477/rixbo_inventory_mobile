import 'package:flutter/material.dart';

class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final String fontFamily;
  final Color? color;
  final TextAlign? align;
  final TextDecoration? textDecoration;
  final int? maxLines;
  final TextOverflow? overflow;

  const CustomText(
    this.text, {
    super.key,
    this.fontSize = 16,
    this.fontFamily = 'Inter',
    this.fontWeight = FontWeight.w400,
    this.color,
    this.align,
    this.maxLines,
    this.overflow, this.textDecoration,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor =
        color ?? Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;

    return Text(
      text,
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontFamily: fontFamily,
        color: themeColor,
        decoration: textDecoration,
      ),
    );
  }
}

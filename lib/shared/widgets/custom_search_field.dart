import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/theme_color.dart';
import '../../core/constants/app_radius.dart';

class CustomSearchField extends StatelessWidget {
  final String hintText;
  final double height;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final void Function(String)? onChanged;

  const CustomSearchField({
    super.key,
    this.hintText = 'Search items',
    this.height = 48,
    this.controller,
    this.focusNode,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: tc.fieldBg,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A101214),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8),
            child: SvgPicture.asset(
              'assets/icons/search.svg',
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(tc.ph, BlendMode.srcIn),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              autofocus: false,
              style: TextStyle(color: tc.ink, fontWeight: FontWeight.w500),
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: tc.ph,
                ),
                border: InputBorder.none,
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

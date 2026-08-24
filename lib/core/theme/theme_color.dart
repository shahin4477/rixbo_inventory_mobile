import 'package:flutter/material.dart';

import '../utils/color_tools.dart';

class ThemeColor {
  static final ThemeColor _instance = ThemeColor._();
  static ThemeColor get instance => _instance;

  ThemeColor._();

  bool _isDark = false;

  /// Call this from any build method with context
  void update(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
  }

  bool get isDark => _isDark;

  Color get backgroundColor =>
      isDark ? HexColor("#101018") : HexColor("#FFFFFF");

  Color get textColorh1 => isDark ? HexColor("#EBEFF5") : HexColor("#0A1017");
  Color get textOpositeColorh1 =>
      isDark ? HexColor("#0A1017") : HexColor("#EBEFF5");

  Color get textColorh2 => isDark ? HexColor("#B3BDC9") : HexColor("#4B5675");

  Color get cardBackgroundColor =>
      isDark ? HexColor("#19191C") : HexColor("#FFFFFF");

  Color get borderColor => isDark ? HexColor("#353B4A") : HexColor("#DFE7FD");

  

  Color get whiteColor => HexColor("#FFFFFF");
  Color get blackColor => HexColor("#000000");

  Color get statusColor => HexColor("#FB8341");

  Color get iconColor => isDark ? HexColor("#8AA2BD") : HexColor("#6B707D");

  Color get activeTextColor => HexColor("#37C390");
  Color get calenderColor => HexColor("#FFC073");
  Color get joinColor => HexColor("#FF4350");

  Color get gradientBorderColor => HexColor("#CA6090");

  Color get activebackgroundColor =>
      isDark ? HexColor("#053725") : HexColor("#EBF9F4");

  Color get listTileBackgroundColor =>
      isDark ? HexColor("#24242D") : HexColor("#F9FCFF");

  Color get starActiveColor => HexColor("#FFC500");
  Color get dateColor => HexColor("#008B8B");

  Color get starDeactiveColor =>
      isDark ? HexColor("#353B4A") : HexColor("#DFE7FD");

  Color get rewoardTileBackColor =>
      isDark ? Color.fromRGBO(255, 242, 235, 0.24) : HexColor("#FFF2EB");

  Color get inventoryIconBackColor =>
      isDark ? HexColor("#2D2D30") : HexColor("#F3F3F5");

  /// New gradient (constant for now, can also be adaptive if needed)
  LinearGradient get visaCardGradient {
    final colors = isDark
        ? const [Color(0xFF021327), Color(0xFF550B37)]
        : const [Color(0xFFA7D2FF), Color(0xFFFFCCE7)];

    return LinearGradient(
      colors: colors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  LinearGradient get mainGradient => const LinearGradient(
    colors: [Color(0xFF021327), Color(0xFF3F8EEF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  LinearGradient get mainGradient2 => const LinearGradient(
    colors: [Color(0xff7B61FF), Color(0xffFF6584)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  Color get singleGradientColor1 => HexColor("#3F8EEF");
  Color get singleGradientColor2 => HexColor("#BA60D1");

  // SVG #########################################

  String get svgDelteFIle =>
      isDark ? "assets/images/errdark.svg" : "assets/images/err.svg";

  // Add other adaptive colors as needed...
  Color get subscriptionGradientColor1 => Color.fromRGBO(27, 132, 255, 0.2);
  Color get subscriptionGradientColor2 => Color.fromRGBO(27, 132, 255, 0);

  // ── App Design System Colors ───────────────────────────────────────────────
  Color get bg        => isDark ? const Color(0xFF0E1012) : const Color(0xFFF5F5F3);
  Color get surface   => isDark ? const Color(0xFF1A1C1E) : const Color(0xFFFFFFFF);
  Color get ink       => isDark ? const Color(0xFFF3F4F5) : const Color(0xFF1A1C1E);
  Color get ink2      => isDark ? const Color(0xFFA9AFB6) : const Color(0xFF595F66);
  Color get ink3      => isDark ? const Color(0xFF7E848C) : const Color(0xFF8B9198);
  Color get ph        => isDark ? const Color(0xFF6E747C) : const Color(0xFF9097A0);
  Color get line      => isDark ? const Color(0x17FFFFFF) : const Color(0xFFECECE9);
  Color get line2     => isDark ? const Color(0x12FFFFFF) : const Color(0xFFF0F0ED);
  Color get chipLine  => const Color(0xFFE6E6E2);
  Color get iconSq    => isDark ? const Color(0xFF26292D) : const Color(0xFFF2F2EF);
  Color get fieldBg   => isDark ? const Color(0xFF1A1C1E) : const Color(0xFFFFFFFF);
  Color get avatarBg  => isDark ? const Color(0xFF34383D) : const Color(0xFF1A1C1E);
  Color get accent    => const Color(0xFF2B50E0);
  Color get amberInk  => isDark ? const Color(0xFFE0A84A) : const Color(0xFF99650F);
  Color get amberDot  => isDark ? const Color(0xFFD4922E) : const Color(0xFFC98A2B);
  Color get amberBg   => isDark ? const Color(0xFFE0A84A).withValues(alpha: 0.18) : const Color(0x1FB47814);
  Color get emInk     => isDark ? const Color(0xFF3FCB92) : const Color(0xFF0B7A52);
  Color get emDot     => const Color(0xFF10A36B);
  Color get emBg      => const Color(0x1F059669);
  Color get redInk    => const Color(0xFFD1453B);
  Color get vipInk    => isDark ? const Color(0xFF3FCB92) : const Color(0xFF1A8A52);
  Color get retailInk => isDark ? const Color(0xFF6FA0F5) : const Color(0xFF2B6FDB);
  Color get wsInk     => isDark ? const Color(0xFFE0A84A) : const Color(0xFFB7831A);
  Color get disabledBg  => const Color(0xFFE4E4E0);
  Color get disabledInk => const Color(0xFFA6ABB1);
  Color get sheetBarrierColor => isDark ? const Color(0x8C000000) : const Color(0x66141618);
  Color get blurHeaderBg => isDark ? const Color(0xD00E1012) : const Color(0xD1F5F5F3);
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme/theme_color.dart';
import '../shared/widgets/custom_text.dart';
import '../../l10n/app_localizations.dart';
import 'customer/customer_page.dart';
import 'dashboard/dashboard_page.dart';
import 'menu/menu_page.dart';
import 'pos/pos_page.dart';
import 'stock_transfer/stock_transfer_page.dart';

class CustomBottomNavigation extends StatefulWidget {
  const CustomBottomNavigation({super.key});

  @override
  State<CustomBottomNavigation> createState() => _CustomBottomNavigationState();
}

class _CustomBottomNavigationState extends State<CustomBottomNavigation> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    DashboardPage(),
    PosPage(),
    StockTransferPage(),
    CustomerPage(),
    MenuPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final clr = ThemeColor.instance;
    clr.update(context);
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: clr.backgroundColor,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: clr.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: clr.borderColor,
              blurRadius: 12,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  iconPath: 'assets/icons/home-dash.svg',
                   label: t.dashboard,
                  isActive: _selectedIndex == 0,
                  onTap: () => setState(() => _selectedIndex = 0),
                ),
                _NavItem(
                  iconPath: 'assets/icons/Bag.svg',
                  label: t.pos,
                  isActive: _selectedIndex == 1,
                  onTap: () => setState(() => _selectedIndex = 1),
                ),
                _NavItem(
                  iconPath: 'assets/icons/rotate.svg',
                  label: t.transfers,
                  isActive: _selectedIndex == 2,
                  onTap: () => setState(() => _selectedIndex = 2),
                ),
                _NavItem(
                  iconPath: 'assets/icons/user.svg',
                  label: t.customers,
                  isActive: _selectedIndex == 3,
                  onTap: () => setState(() => _selectedIndex = 3),
                ),
                _NavItem(
                  iconPath: 'assets/icons/list.svg',
                  label: t.menu,
                  isActive: _selectedIndex == 4,
                  onTap: () => setState(() => _selectedIndex = 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.iconPath,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final clr = ThemeColor.instance;
    clr.update(context);
    final activeColor = clr.accent;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              iconPath,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isActive ? activeColor : clr.iconColor,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4),
            CustomText(
              label,
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? activeColor : clr.textColorh2,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

import '../../core/storage/app_storage.dart';
import 'auth_provider.dart';
import 'login_page.dart';
import '../bottom_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initSplash());
  }

  Future<void> _initSplash() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.loadUserRole();
    if (!mounted) return;

    if (authProvider.userRole != null && authProvider.userRole!.isNotEmpty) {
      _goHome();
      return;
    }

    final token = await AppStorage.getToken();
    if (!mounted) return;

    if (token == null || token.isEmpty) {
      _goLogin();
      return;
    }

    await authProvider.fetchUserDetails();
    if (!mounted) return;

    if (authProvider.userRole != null && authProvider.userRole!.isNotEmpty) {
      _goHome();
    } else {
      _goLogin();
    }
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CustomBottomNavigation()),
    );
  }

  void _goLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: SvgPicture.asset(
          'assets/images/splash-screen.svg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

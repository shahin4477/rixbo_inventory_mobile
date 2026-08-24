import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_color.dart';
import '../../core/utils/error_functions.dart';
import 'auth_provider.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';
import '../bottom_navigation.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _keepSignedIn = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      keepSignedIn: _keepSignedIn,
    );

    if (!mounted) return;

    if (success) {
      ErrorFunctions.showSuccessToast('Login Successfully');
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CustomBottomNavigation()),
      );
    } else {
      final error = authProvider.error ?? 'Login failed. Please try again.';
      ErrorFunctions.showErrorToast(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clr = ThemeColor.instance;
    clr.update(context);
    final isDark = clr.isDark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF101018) : const Color(0xFFF2F4F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [           

                Row(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          'assets/images/shape-24.svg',
                          width: 38,
                          height: 38,                          
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Rixbo Inventory',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: clr.textColorh1,
                            fontFamily: 'Inter',
                          ),
                        ),
                        
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Title ──
                Text(
                  'Welcome to',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: clr.textColorh1,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to manage stock transfers\nacross your branches.',
                  style: TextStyle(
                    fontSize: 14,
                    color: clr.textColorh2,
                    fontFamily: 'Inter',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 36),

                // ── Email field ──
                _label('Email address', clr),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(
                    color: clr.textColorh1,
                    fontFamily: 'Inter',
                    fontSize: 14,
                  ),
                  decoration: _inputDecoration(
                    hintText: 'email@example.com',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(13),
                      child: SvgPicture.asset(
                        'assets/icons/envelope.svg',
                        width: 18,
                        height: 18,
                        colorFilter: ColorFilter.mode(
                          clr.iconColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                    clr: clr,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter your email address';
                    }
                    if (!val.contains('@')) {
                      return 'Incorrect email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Password field ──
                _label('Password', clr),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  style: TextStyle(
                    color: clr.textColorh1,
                    fontFamily: 'Inter',
                    fontSize: 14,
                  ),
                  decoration: _inputDecoration(
                    hintText: '••••••••',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Icon(
                        Icons.lock_outline,
                        size: 20,
                        color: clr.iconColor,
                      ),
                    ),
                    suffixIcon: GestureDetector(
                      onTap: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: SvgPicture.asset(
                          'assets/icons/eye.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(
                            _obscurePassword
                                ? clr.iconColor
                                : const Color(0xFF3F8EEF),
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    clr: clr,
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // ── Keep me signed in + Forgot ──
                Row(
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: Checkbox(
                        value: _keepSignedIn,
                        onChanged: (val) =>
                            setState(() => _keepSignedIn = val ?? false),
                        activeColor: const Color(0xFF3F8EEF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        side: BorderSide(color: clr.iconColor),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _keepSignedIn = !_keepSignedIn),
                      child: Text(
                        'Keep me signed in',
                        style: TextStyle(
                          fontSize: 13,
                          color: clr.textColorh1,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ForgotPasswordPage(),
                        ),
                      ),
                      child: const Text(
                        'Forgot?',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF3F8EEF),
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // ── Sign in button ──
                Consumer<AuthProvider>(
                  builder: (context, auth, _) {
                    return SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: auth.isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3F8EEF),
                          disabledBackgroundColor:
                              const Color(0xFF3F8EEF).withValues(alpha: 0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: auth.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sign in',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 32),

                // ── Create account ──
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    ),
                    child: RichText(
                      text: TextSpan(
                        text: "Don't have an account? ",
                        style: TextStyle(
                          fontSize: 13,
                          color: clr.textColorh2,
                          fontFamily: 'Inter',
                        ),
                        children: const [
                          TextSpan(
                            text: 'Create one',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF3F8EEF),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // const SizedBox(height: 16),

                // ── Trouble signing in ──
                // Center(
                //   child: RichText(
                //     text: TextSpan(
                //       text: 'Trouble signing in? ',
                //       style: TextStyle(
                //         fontSize: 13,
                //         color: clr.textColorh2,
                //         fontFamily: 'Inter',
                //       ),
                //       children: const [
                //         TextSpan(
                //           text: 'Contact IT',
                //           style: TextStyle(
                //             fontWeight: FontWeight.w700,
                //             color: Color(0xFF0A1017),
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, ThemeColor clr) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: clr.textColorh1,
        fontFamily: 'Inter',
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required Widget prefixIcon,
    Widget? suffixIcon,
    required ThemeColor clr,
  }) {
    final isDark = clr.isDark;
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: clr.textColorh2,
        fontSize: 14,
        fontFamily: 'Inter',
      ),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDark ? const Color(0xFF19191C) : Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: clr.borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: clr.borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF3F8EEF), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_color.dart';
import '../../core/utils/error_functions.dart';
import '../bottom_navigation.dart';
import 'register_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<RegisterProvider>(context, listen: false);
    final success = await provider.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (success) {
      ErrorFunctions.showSuccessToast('Account created successfully!');
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CustomBottomNavigation()),
      );
    } else {
      final status = provider.status;
      final error = provider.error ?? 'Registration failed. Please try again.';
      if (status == RegisterStatus.offlinePending) {
        ErrorFunctions.showWarningToast(error);
      } else {
        ErrorFunctions.showErrorToast(error);
      }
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
                // ── Back button + Logo ──
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E1E2A)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: clr.borderColor),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: clr.textColorh1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E2A) : Colors.black,
                        borderRadius: BorderRadius.circular(10),
                        border: isDark
                            ? Border.all(color: const Color(0xFF353B4A))
                            : null,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: SvgPicture.asset(
                        'assets/images/shape-24.svg',
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ── Title ──
                Text(
                  'Create account',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: clr.textColorh1,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Fill in your details to get started.',
                  style: TextStyle(
                    fontSize: 14,
                    color: clr.textColorh2,
                    fontFamily: 'Inter',
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 36),

                // ── Full Name ──
                _label('Full name', clr),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  style: TextStyle(
                    color: clr.textColorh1,
                    fontFamily: 'Inter',
                    fontSize: 14,
                  ),
                  decoration: _inputDecoration(
                    hintText: 'John Doe',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 20,
                        color: clr.iconColor,
                      ),
                    ),
                    clr: clr,
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter your full name';
                    }
                    if (val.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Email ──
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
                      return 'Please enter your email';
                    }
                    if (!val.contains('@') || !val.contains('.')) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Password ──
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
                      return 'Please enter a password';
                    }
                    if (val.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // ── Confirm Password ──
                _label('Confirm password', clr),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirm,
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
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: SvgPicture.asset(
                          'assets/icons/eye.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(
                            _obscureConfirm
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
                      return 'Please confirm your password';
                    }
                    if (val != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 36),

                // ── Register button ──
                Consumer<RegisterProvider>(
                  builder: (context, reg, _) {
                    final isPending = reg.status == RegisterStatus.offlinePending;
                    return Column(
                      children: [
                        if (isPending) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: clr.amberBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: clr.amberDot.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.wifi_off_rounded,
                                    size: 16, color: clr.amberInk),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Registration saved — will complete when connected.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: clr.amberInk,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: reg.isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3F8EEF),
                              disabledBackgroundColor:
                                  const Color(0xFF3F8EEF).withValues(alpha: 0.6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: reg.isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : Text(
                                    isPending ? 'Try again' : 'Create account',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // ── Sign in link ──
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: RichText(
                      text: TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(
                          fontSize: 13,
                          color: clr.textColorh2,
                          fontFamily: 'Inter',
                        ),
                        children: const [
                          TextSpan(
                            text: 'Sign in',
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
        borderSide:
            const BorderSide(color: Color(0xFF3F8EEF), width: 1.5),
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

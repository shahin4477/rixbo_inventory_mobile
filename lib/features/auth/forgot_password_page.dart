import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_color.dart';
import '../../core/utils/error_functions.dart';
import 'forgot_password_provider.dart';
import 'reset_password_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<ForgotPasswordProvider>(context, listen: false);
    final email = _emailController.text.trim();
    final message = await provider.requestReset(email: email);

    if (!mounted) return;

    if (message != null) {
      ErrorFunctions.showSuccessToast(message);
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResetPasswordPage(email: email)),
      );
    } else {
      ErrorFunctions.showErrorToast(provider.error ?? 'Something went wrong. Please try again.');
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
                // ── Back button ──
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E2A) : Colors.white,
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
                const SizedBox(height: 28),

                // ── Title ──
                Text(
                  'Forgot password?',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: clr.textColorh1,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your email address and we\'ll send you a link to reset your password.',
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
                      child: Icon(
                        Icons.mail_outline_rounded,
                        size: 20,
                        color: clr.iconColor,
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
                const SizedBox(height: 36),

                // ── Send reset link button ──
                Consumer<ForgotPasswordProvider>(
                  builder: (context, provider, _) {
                    return SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: provider.isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3F8EEF),
                          disabledBackgroundColor:
                              const Color(0xFF3F8EEF).withValues(alpha: 0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: provider.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Send Link',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontFamily: 'Inter',
                                ),
                              ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // ── Have a reset code already ──
                Center(
                  child: GestureDetector(
                    onTap: () {
                      final email = _emailController.text.trim();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ResetPasswordPage(email: email),
                        ),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        text: 'Already have a reset code? ',
                        style: TextStyle(
                          fontSize: 13,
                          color: clr.textColorh2,
                          fontFamily: 'Inter',
                        ),
                        children: const [
                          TextSpan(
                            text: 'Reset password',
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

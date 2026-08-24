import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../core/utils/error_functions.dart';
import 'profile_provider.dart';

class PasswordAndSecurity extends StatefulWidget {
  const PasswordAndSecurity({super.key});

  @override
  State<PasswordAndSecurity> createState() => _PasswordAndSecurityState();
}

class _PasswordAndSecurityState extends State<PasswordAndSecurity> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String? _focusedField;
  ProfileProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<ProfileProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider!.startSyncListener();
    });
  }

  @override
  void dispose() {
    _provider?.disposeSync();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProfileProvider>();
    final result = await provider.changePassword(
      currentPassword: _currentPasswordController.text.trim(),
      password: _newPasswordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    if (!mounted) return;

    if (result['queued'] == true) {
      ErrorFunctions.showSuccessToast(
        result['message']?.toString() ??
            'You are offline. Your password will be updated once reconnected.',
      );
      Navigator.maybePop(context);
    } else if (result['success'] == true) {
      ErrorFunctions.showSuccessToast('Password changed successfully.');
      Navigator.maybePop(context);
    } else {
      ErrorFunctions.showErrorToast(
        result['message']?.toString() ?? 'Failed to change password.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: tc.bg,
      appBar: _buildAppBar(context, tc),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + AppSpacing.s20,
          left: AppSpacing.gutter,
          right: AppSpacing.gutter,
          bottom: AppSpacing.s20 + MediaQuery.of(context).padding.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildIntroCard(tc),
              const SizedBox(height: AppSpacing.s20),
              Consumer<ProfileProvider>(
                builder: (_, provider, _) => provider.hasPendingPasswordChange
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s20),
                        child: _buildPendingBanner(tc),
                      )
                    : const SizedBox.shrink(),
              ),
              _sectionLabel('CHANGE PASSWORD', tc),
              const SizedBox(height: AppSpacing.s8),
              _buildFieldCard(tc, [
                _buildPasswordField(
                  ctrl: _currentPasswordController,
                  label: 'Current Password',
                  hint: 'Enter your current password',
                  fieldKey: 'current',
                  obscure: _obscureCurrent,
                  onToggle: () =>
                      setState(() => _obscureCurrent = !_obscureCurrent),
                  tc: tc,
                  validator: (val) => (val == null || val.isEmpty)
                      ? 'Please enter your current password'
                      : null,
                ),
                _divider(tc),
                _buildPasswordField(
                  ctrl: _newPasswordController,
                  label: 'New Password',
                  hint: 'Enter a new password',
                  fieldKey: 'new',
                  obscure: _obscureNew,
                  onToggle: () => setState(() => _obscureNew = !_obscureNew),
                  tc: tc,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Please enter a new password';
                    }
                    if (val.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    return null;
                  },
                ),
                _divider(tc),
                _buildPasswordField(
                  ctrl: _confirmPasswordController,
                  label: 'Confirm New Password',
                  hint: 'Re-enter your new password',
                  fieldKey: 'confirm',
                  obscure: _obscureConfirm,
                  onToggle: () =>
                      setState(() => _obscureConfirm = !_obscureConfirm),
                  tc: tc,
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Please confirm your new password';
                    }
                    if (val != _newPasswordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: AppSpacing.s20),
              _buildUpdateButton(tc),
              const SizedBox(height: AppSpacing.s20),
              _buildSecurityNote(tc),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeColor tc) {
    final t = AppLocalizations.of(context)!;
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: tc.blurHeaderBg,
              border: Border(bottom: BorderSide(color: tc.line, width: 1)),
            ),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: kToolbarHeight,
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    IconButton(
                      icon: Icon(Icons.chevron_left_rounded,
                          color: tc.ink, size: 34),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          t.passwordAndSecurity,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: tc.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroCard(ThemeColor tc) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x0A101214), blurRadius: 22, offset: Offset(0, 8)),
          BoxShadow(color: Color(0x0A101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: tc.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Icon(Icons.shield_outlined, size: 28, color: tc.accent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep Your Account Secure',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: tc.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Create a new password to protect your account.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    height: 1.4,
                    color: tc.ink3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingBanner(ThemeColor tc) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: tc.amberBg,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.amberInk.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, size: 18, color: tc.amberInk),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'A password change is pending. It will be applied automatically once you are back online.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: tc.amberInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldCard(ThemeColor tc, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required String fieldKey,
    required bool obscure,
    required VoidCallback onToggle,
    required ThemeColor tc,
    String? Function(String?)? validator,
  }) {
    final isFocused = _focusedField == fieldKey;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Icon(Icons.lock_outline_rounded,
                color: isFocused ? tc.accent : tc.ink3, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: isFocused ? tc.accent : tc.ph,
                      ),
                    ),
                    Text(
                      ' *',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: tc.redInk,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Focus(
                  onFocusChange: (hasFocus) {
                    setState(() {
                      _focusedField = hasFocus ? fieldKey : null;
                    });
                  },
                  child: TextFormField(
                    controller: ctrl,
                    obscureText: obscure,
                    validator: validator,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: tc.ink,
                    ),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        color: tc.ph,
                      ),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      border: InputBorder.none,
                      errorStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: tc.redInk,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 12),
              child: SvgPicture.asset(
                'assets/icons/eye.svg',
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  obscure ? tc.ink3 : tc.accent,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(ThemeColor tc) {
    return Padding(
      padding: const EdgeInsets.only(left: 48),
      child: Divider(height: 1, thickness: 1, color: tc.line2),
    );
  }

  Widget _sectionLabel(String text, ThemeColor tc) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: tc.ph,
      ),
    );
  }

  Widget _buildUpdateButton(ThemeColor tc) {
    return Consumer<ProfileProvider>(
      builder: (_, provider, _) {
        final loading = provider.isChangingPassword;
        return GestureDetector(
          onTap: loading ? null : _submit,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: loading ? tc.disabledBg : tc.accent,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: loading
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x29101214),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
            ),
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: tc.disabledInk,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Update Password',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSecurityNote(ThemeColor tc) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_user_outlined, size: 16, color: tc.ink3),
          const SizedBox(width: 8),
          Text(
            'Your password is securely encrypted.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: tc.ink3,
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../core/utils/error_functions.dart';
import '../../shared/widgets/confirmation_modal.dart';
import '../auth/login_page.dart';
import 'profile_provider.dart';

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  bool _obscure = true;
  bool _focused = false;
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
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _confirmAndDelete() async {
    if (!_formKey.currentState!.validate()) return;

    await showConfirmationDialog(
      context: context,
      title: 'Delete Account',
      description:
          'This will permanently delete your account and all associated data. This action cannot be undone.',
      confirmText: 'Delete',
      onConfirm: _submit,
    );
  }

  Future<void> _submit() async {
    final provider = context.read<ProfileProvider>();
    final result = await provider.deleteAccount(
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (result['queued'] == true) {
      ErrorFunctions.showSuccessToast(
        result['message']?.toString() ??
            'You are offline. Your account will be deleted once reconnected.',
      );
      Navigator.maybePop(context);
    } else if (result['success'] == true) {
      ErrorFunctions.showSuccessToast('Account deleted successfully.');
      await Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } else {
      ErrorFunctions.showErrorToast(
        result['message']?.toString() ?? 'Failed to delete account.',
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
                builder: (_, provider, _) => provider.hasPendingAccountDeletion
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s20),
                        child: _buildPendingBanner(tc),
                      )
                    : const SizedBox.shrink(),
              ),
              _sectionLabel('CONFIRM PASSWORD', tc),
              const SizedBox(height: AppSpacing.s8),
              _buildFieldCard(tc),
              const SizedBox(height: AppSpacing.s20),
              _buildDeleteButton(tc),
              const SizedBox(height: AppSpacing.s20),
              _buildSecurityNote(tc),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeColor tc) {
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
                          'Delete Account',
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
              color: tc.redInk.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.field),
            ),
            child: Icon(Icons.warning_amber_rounded, size: 28, color: tc.redInk),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Delete Your Account',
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
                  'This action is permanent and cannot be undone. All your data will be deleted.',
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
              'An account deletion is pending. It will be applied automatically once you are back online.',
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

  Widget _buildFieldCard(ThemeColor tc) {
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: _buildPasswordField(tc),
    );
  }

  Widget _buildPasswordField(ThemeColor tc) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Icon(Icons.lock_outline_rounded,
                color: _focused ? tc.redInk : tc.ink3, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Password',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: _focused ? tc.redInk : tc.ph,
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
                  onFocusChange: (hasFocus) =>
                      setState(() => _focused = hasFocus),
                  child: TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    validator: (val) => (val == null || val.isEmpty)
                        ? 'Please enter your password'
                        : null,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: tc.ink,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Enter your password to confirm',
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
            onTap: () => setState(() => _obscure = !_obscure),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, top: 12),
              child: SvgPicture.asset(
                'assets/icons/eye.svg',
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(
                  _obscure ? tc.ink3 : tc.redInk,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ],
      ),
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

  Widget _buildDeleteButton(ThemeColor tc) {
    return Consumer<ProfileProvider>(
      builder: (_, provider, _) {
        final loading = provider.isDeletingAccount;
        return GestureDetector(
          onTap: loading ? null : _confirmAndDelete,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: loading ? tc.disabledBg : tc.redInk,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: loading
                  ? null
                  : [
                      BoxShadow(
                        color: tc.redInk.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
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
                      'Delete My Account',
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
          Icon(Icons.info_outline_rounded, size: 16, color: tc.ink3),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Deleting your account removes all of your data and cannot be reversed.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: tc.ink3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

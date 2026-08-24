import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/widgets/custom_toaster.dart';
import 'profile_model.dart';
import 'profile_provider.dart';

class EditProfilePage extends StatefulWidget {
  final ProfileData profile;

  const EditProfilePage({super.key, required this.profile});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;

  String? _focusedField;

  @override
  void initState() {
    super.initState();
    _nameCtrl    = TextEditingController(text: widget.profile.name);
    _emailCtrl   = TextEditingController(text: widget.profile.email);
    _phoneCtrl   = TextEditingController(text: widget.profile.phone ?? '');
    _addressCtrl = TextEditingController(text: widget.profile.address ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final t = AppLocalizations.of(context)!;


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
              _sectionLabel(t.basicInformation, tc),
              const SizedBox(height: AppSpacing.s8),
              _buildFieldCard(tc, [
                _buildField(
                  ctrl: _nameCtrl,
                  label: t.fullName,
                  hint: t.enterYourFullName,
                  icon: Icons.person_outline_rounded,
                  fieldKey: 'name',
                  tc: tc,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? t.nameIsRequired : null,
                ),
                _divider(tc),
                _buildField(
                  ctrl: _emailCtrl,
                  label: t.emailAddress,
                  hint: 'Enter your email',
                  icon: Icons.mail_outline_rounded,
                  fieldKey: 'email',
                  tc: tc,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
              ]),
              const SizedBox(height: AppSpacing.s20),
              _sectionLabel(t.contact, tc),
              const SizedBox(height: AppSpacing.s8),
              _buildFieldCard(tc, [
                _buildField(
                  ctrl: _phoneCtrl,
                  label: t.phoneNumber,
                  hint: 'e.g. 01700000000',
                  icon: Icons.phone_outlined,
                  fieldKey: 'phone',
                  tc: tc,
                  keyboardType: TextInputType.phone,
                  required: false,
                ),
                _divider(tc),
                _buildField(
                  ctrl: _addressCtrl,
                  label: t.address,
                  hint: 'e.g. Dhaka, Bangladesh',
                  icon: Icons.location_on_outlined,
                  fieldKey: 'address',
                  tc: tc,
                  required: false,
                  maxLines: 2,
                ),
              ]),
              const SizedBox(height: AppSpacing.s20),
              _buildSaveButton(context, tc),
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
                      icon: Icon(Icons.chevron_left_rounded, color: tc.ink, size: 34),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          t.editProfile,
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required IconData icon,
    required String fieldKey,
    required ThemeColor tc,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool required = true,
    int maxLines = 1,
  }) {
    final isFocused = _focusedField == fieldKey;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Icon(icon, color: isFocused ? tc.accent : tc.ink3, size: 18),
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
                    if (required)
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
                    keyboardType: keyboardType,
                    maxLines: maxLines,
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

  Widget _buildSaveButton(BuildContext context, ThemeColor tc) {

    final t = AppLocalizations.of(context)!;

    return Consumer<ProfileProvider>(
      builder: (_, provider, _) {

        final saving = provider.isSaving;
        return GestureDetector(
          onTap: saving ? null : _submit,
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: saving ? tc.disabledBg : tc.accent,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: saving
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
              child: saving
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: tc.disabledInk,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      t.update,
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProfileProvider>();
    final ok = await provider.updateProfile(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
    );

    if (!mounted) return;
    if (ok) {
      AppToaster.success('Profile updated successfully');
      Navigator.maybePop(context);
    } else {
      AppToaster.error(provider.error ?? 'Update failed. Please try again.');
    }
  }
}

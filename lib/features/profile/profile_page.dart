import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/services/locale_provider.dart';
import '../../core/services/network_provider.dart';
import '../../core/theme/theme_color.dart';
import '../../shared/controllers/theme_controller.dart';
import '../../shared/widgets/confirmation_modal.dart';
import '../../core/utils/error_functions.dart';
import '../auth/auth_provider.dart';
import '../auth/login_page.dart';

import 'delete_account_page.dart';
import 'edit_profile_page.dart';
import 'password_and_security.dart';
import 'personal_info_page.dart';
import 'profile_provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tc = ThemeColor.instance..update(context);
    final auth = Provider.of<AuthProvider>(context);
    final themeCtrl = Provider.of<ThemeController>(context);
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: tc.bg,
      appBar: _buildAppBar(context, tc),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height:
                  MediaQuery.of(context).padding.top +
                  kToolbarHeight +
                  AppSpacing.s20,
            ),

            _buildAvatarSection(auth, tc),
            const SizedBox(height: AppSpacing.s20),

            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.gutter,
                right: AppSpacing.gutter,
                bottom: AppSpacing.s8,
              ),
              child: _sectionLabel(t.account, tc),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: _buildAccountCard(tc),
            ),
            const SizedBox(height: AppSpacing.s20),

            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.gutter,
                right: AppSpacing.gutter,
                bottom: AppSpacing.s8,
              ),
              child: _sectionLabel(t.preferences, tc),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: _buildPreferencesCard(context, themeCtrl, tc),
            ),
            const SizedBox(height: AppSpacing.s20),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: _buildSignOut(context, tc),
            ),

            SizedBox(
              height: AppSpacing.s20 + MediaQuery.of(context).padding.bottom,
            ),
          ],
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
                      icon: Icon(
                        Icons.chevron_left_rounded,
                        color: tc.ink,
                        size: 34,
                      ),
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        Navigator.maybePop(context);
                      },
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          t.profile,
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
                    Consumer<ProfileProvider>(
                      builder: (_, profileProv, _) => IconButton(
                        icon: Icon(
                          Icons.edit_outlined,
                          color: tc.ink,
                          size: 22,
                        ),
                        onPressed: profileProv.profile == null
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProfilePage(
                                    profile: profileProv.profile!,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection(AuthProvider auth, ThemeColor tc) {
    final initials = _initials(auth.userName);
    final isOnline = Provider.of<NetworkProvider>(context).isOnline;

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: tc.avatarBg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 3,
              right: 3,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isOnline ? tc.emDot : tc.ink3,
                  shape: BoxShape.circle,
                  border: Border.all(color: tc.surface, width: 2.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (auth.userName != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Text(
              auth.userName!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: tc.ink,
              ),
            ),
          ),
        const SizedBox(height: 4),
        if (auth.userEmail != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: tc.surface,
              borderRadius: BorderRadius.circular(AppRadius.chip),
              border: Border.all(color: tc.chipLine),
            ),
            child: Text(
              auth.userEmail!,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
                color: tc.ink2,
              ),
            ),
          ),
      ],
    );
  }

  Widget _sectionLabel(String text, ThemeColor tc) {
    return Text(
      text,
      style: AppText.label.copyWith(color: tc.ph, letterSpacing: 0.5),
    );
  }

  Widget _buildAccountCard(ThemeColor tc) {
    final t = AppLocalizations.of(context)!;

    return _ListCard(
      surface: tc.surface,
      line: tc.line,
      children: [
        _ListRow(
          icon: Icons.person_outline_rounded,
          label: t.personalInformation,
          ink: tc.ink,
          ink3: tc.ink3,
          trailing: Icon(Icons.chevron_right_rounded, color: tc.ink3, size: 20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PersonalInfoPage()),
          ),
        ),
        _InsetDivider(line2: tc.line2),
        _ListRow(
          icon: Icons.lock_outline_rounded,
          label: t.passwordAndSecurity,
          ink: tc.ink,
          ink3: tc.ink3,
          trailing: Icon(Icons.chevron_right_rounded, color: tc.ink3, size: 20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PasswordAndSecurity()),
          ),
        ),
        _InsetDivider(line2: tc.line2),
        _ListRow(
          icon: Icons.delete_outline_rounded,
          label: 'Delete Account',
          ink: tc.redInk,
          ink3: tc.redInk,
          trailing: Icon(Icons.chevron_right_rounded, color: tc.redInk, size: 20),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DeleteAccountPage()),
          ),
        ),
      ],
    );
  }

  Widget _buildPreferencesCard(
    BuildContext context,
    ThemeController themeCtrl,
    ThemeColor tc,
  ) {
    final t = AppLocalizations.of(context)!;

    return _ListCard(
      surface: tc.surface,
      line: tc.line,
      children: [
        _ListRow(
          icon: Icons.dark_mode_outlined,
          label: t.darkMode,
          ink: tc.ink,
          ink3: tc.ink3,
          trailing: Switch(
            value: themeCtrl.isDark,
            onChanged: (_) => themeCtrl.toggleTheme(),
            activeThumbColor: Colors.white,
            activeTrackColor: tc.accent,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        // _InsetDivider(line2: tc.line2),
       
        _InsetDivider(line2: tc.line2),
        _ListRow(
          icon: Icons.language_outlined,
          label: t.language,
          ink: tc.ink,
          ink3: tc.ink3,
          onTap: () => _showLanguagePicker(context),
          trailing: Text(
            _currentLanguageLabel(context),
            style: AppText.meta.copyWith(color: tc.ink3),
          ),
        ),
      ],
    );
  }

  Widget _buildSignOut(BuildContext context, ThemeColor tc) {
    final t = AppLocalizations.of(context)!;
    return GestureDetector(
      onTap: () => showConfirmationDialog(
        context: context,
        title: t.logout,
        description: t.areYouSureYouWantToLogout,
        confirmText: t.logout,
        iconPath: 'assets/icons/door-open.svg',
        isSvg: true,
        onConfirm: () async {
          await Provider.of<AuthProvider>(context, listen: false).logout();
          ErrorFunctions.showSuccessToast(t.logoutSuccessfully);
          if (!context.mounted) return;
          await Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        },
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          border: Border.all(color: tc.line),
          boxShadow: const [
            BoxShadow(
              color: Color(0x04101214),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: tc.redInk, size: 18),
            const SizedBox(width: 8),
            Text(
              t.logout,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: tc.redInk,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }

  String _currentLanguageLabel(BuildContext context) {
    final locale = Provider.of<LocaleProvider>(context, listen: false).locale;
    return locale.languageCode == 'bn' ? 'বাংলা' : 'English';
  }

  void _showLanguagePicker(BuildContext context) {
    final tc = ThemeColor.instance..update(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: tc.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sheet),
        ),
      ),
      builder: (ctx) {
        final localeProvider = Provider.of<LocaleProvider>(ctx, listen: false);
        final t = AppLocalizations.of(context)!;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 5,
                  decoration: BoxDecoration(
                    color: tc.ink3,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                t.language,
                style: AppText.sectionHead.copyWith(color: tc.ink),
              ),
              const SizedBox(height: 16),
              _langTile(ctx, 'English', 'en', localeProvider, tc),
              // const SizedBox(height: 8),
              // _langTile(ctx, 'বাংলা', 'bn', localeProvider, tc),
            ],
          ),
        );
      },
    );
  }

  Widget _langTile(
    BuildContext ctx,
    String label,
    String code,
    LocaleProvider provider,
    ThemeColor tc,
  ) {
    final isSelected = provider.locale.languageCode == code;
    return InkWell(
      onTap: () {
        provider.setLocale(Locale(code));
        Navigator.pop(ctx);
      },
      borderRadius: BorderRadius.circular(AppRadius.field),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? tc.accent.withValues(alpha: 0.1) : tc.surface,
          borderRadius: BorderRadius.circular(AppRadius.field),
          border: Border.all(color: isSelected ? tc.accent : tc.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: AppText.body.copyWith(color: tc.ink)),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: tc.accent, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final Color surface;
  final Color line;
  final List<Widget> children;

  const _ListCard({
    required this.surface,
    required this.line,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x04101214),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _InsetDivider extends StatelessWidget {
  final Color line2;
  const _InsetDivider({required this.line2});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 50),
      child: Divider(height: 1, thickness: 1, color: line2),
    );
  }
}

class _ListRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color ink3;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _ListRow({
    required this.icon,
    required this.label,
    required this.ink,
    required this.ink3,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, color: ink3, size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: ink,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}


import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_text.dart';
import '../../core/theme/theme_color.dart';
import 'edit_profile_page.dart';
import 'profile_model.dart';
import 'profile_provider.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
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

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: tc.bg,
      appBar: _buildAppBar(context, tc),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.profile == null) {
            return Center(
              child: CircularProgressIndicator(
                color: tc.accent,
                strokeWidth: 2,
              ),
            );
          }

          final profile = provider.profile;
          if (profile == null) {
            return _buildEmpty(tc);
          }

          return SingleChildScrollView(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + AppSpacing.s20,
              left: AppSpacing.gutter,
              right: AppSpacing.gutter,
              bottom: AppSpacing.s20 + MediaQuery.of(context).padding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatarCard(profile, tc),
                const SizedBox(height: AppSpacing.s20),
                _sectionLabel('PROFILE DETAILS', tc),
                const SizedBox(height: AppSpacing.s8),
                _buildDetailsCard(profile, tc),
                const SizedBox(height: AppSpacing.s20),
                _sectionLabel('ACCOUNT', tc),
                const SizedBox(height: AppSpacing.s8),
                _buildAccountCard(profile, tc),
              ],
            ),
          );
        },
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
                      icon: Icon(Icons.chevron_left_rounded, color: tc.ink, size: 34),
                      onPressed: () => Navigator.maybePop(context),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          'Personal Information',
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
                      builder: (_, provider, __) => IconButton(
                        icon: Icon(Icons.edit_outlined, color: tc.ink, size: 22),
                        onPressed: provider.profile == null
                            ? null
                            : () => _openEdit(context, provider.profile!),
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

  Widget _buildAvatarCard(ProfileData profile, ThemeColor tc) {
    final initials = _initials(profile.name);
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
            width: 62,
            height: 62,
            decoration: BoxDecoration(color: tc.avatarBg, shape: BoxShape.circle),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name.isEmpty ? '—' : profile.name,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: tc.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.email,
                  style: AppText.meta.copyWith(color: tc.ink3),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: profile.emailVerified
                        ? tc.emBg
                        : tc.amberBg,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        profile.emailVerified
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                        size: 11,
                        color: profile.emailVerified ? tc.emInk : tc.amberInk,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        profile.emailVerified ? 'Verified' : 'Unverified',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: profile.emailVerified ? tc.emInk : tc.amberInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(ProfileData profile, ThemeColor tc) {
    return _InfoCard(
      tc: tc,
      rows: [
        _InfoRow(
          icon: Icons.person_outline_rounded,
          label: 'Full Name',
          value: profile.name.isEmpty ? '—' : profile.name,
          tc: tc,
        ),
        _InfoRow(
          icon: Icons.mail_outline_rounded,
          label: 'Email Address',
          value: profile.email,
          tc: tc,
        ),
        _InfoRow(
          icon: Icons.phone_outlined,
          label: 'Phone Number',
          value: profile.phone?.isNotEmpty == true ? profile.phone! : '—',
          tc: tc,
          isMono: profile.phone != null,
        ),
        _InfoRow(
          icon: Icons.location_on_outlined,
          label: 'Address',
          value: profile.address?.isNotEmpty == true ? profile.address! : '—',
          tc: tc,
          isLast: true,
        ),
      ],
    );
  }

  Widget _buildAccountCard(ProfileData profile, ThemeColor tc) {
    return _InfoCard(
      tc: tc,
      rows: [
        _InfoRow(
          icon: Icons.tag_rounded,
          label: 'Account ID',
          value: '#${profile.id}',
          tc: tc,
          isMono: true,
        ),
        _InfoRow(
          icon: Icons.verified_user_outlined,
          label: 'Email Verified',
          value: profile.emailVerified ? 'Yes' : 'No',
          tc: tc,
          valueColor: profile.emailVerified ? tc.emInk : tc.amberInk,
          isLast: true,
        ),
      ],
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

  Widget _buildEmpty(ThemeColor tc) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_off_outlined, size: 48, color: tc.ink3),
          const SizedBox(height: 12),
          Text(
            'Could not load profile',
            style: AppText.body.copyWith(color: tc.ink2),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.read<ProfileProvider>().loadProfile(),
            child: Text('Retry', style: TextStyle(color: tc.accent)),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }

  void _openEdit(BuildContext context, ProfileData profile) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProfilePage(profile: profile)),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final ThemeColor tc;
  final List<Widget> rows;

  const _InfoCard({required this.tc, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tc.surface,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        border: Border.all(color: tc.line),
        boxShadow: const [
          BoxShadow(color: Color(0x04101214), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(children: rows),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final ThemeColor tc;
  final bool isMono;
  final bool isLast;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.tc,
    this.isMono = false,
    this.isLast = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, color: tc.ink3, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: tc.ph,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: isMono
                          ? TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: valueColor ?? tc.ink,
                            )
                          : TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: valueColor ?? tc.ink,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.only(left: 48),
            child: Divider(height: 1, thickness: 1, color: tc.line2),
          ),
      ],
    );
  }
}

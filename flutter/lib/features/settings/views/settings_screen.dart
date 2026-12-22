import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/router/routes.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import 'widgets/password_section.dart';
import 'widgets/profile_section.dart';
import 'widgets/sessions_section.dart';

enum SettingsTab {
  profile,
  password,
  sessions;

  static SettingsTab parse(String? value) =>
      values.firstWhere((t) => t.name == value, orElse: () => profile);

  String get label => switch (this) {
    profile => 'Profile',
    password => 'Password',
    sessions => 'Sessions',
  };
}

/// The signed-in account's settings: profile + photo, password, and the
/// devices it is signed in on. Admins and users alike.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.tab = SettingsTab.profile});

  final SettingsTab tab;

  static const _tabPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs,
  );

  @override
  Widget build(BuildContext context) {
    final pad = context.screenSize == ScreenSize.compact
        ? AppSpacing.lg
        : AppSpacing.xxl;

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: context.text.h2.copyWith(letterSpacing: -0.8),
              ),
              Gap.xs,
              Text(
                'Your profile, password and signed-in devices.',
                style: context.text.muted,
              ),
              Gap.xl,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ShadTabs<SettingsTab>(
                  value: tab,
                  // Phones: tabs keep their width and scroll sideways.
                  scrollable: context.screenSize == ScreenSize.compact,
                  onChanged: (t) => SettingsRoute(tab: t.name).go(context),
                  tabs: [
                    for (final t in SettingsTab.values)
                      ShadTab(
                        value: t,
                        padding: _tabPadding,
                        child: Text(t.label),
                      ),
                  ],
                ),
              ),
              Gap.lg,
              switch (tab) {
                SettingsTab.profile => const ProfileSection(),
                SettingsTab.password => const PasswordSection(),
                SettingsTab.sessions => const SessionsSection(),
              },
            ],
          ),
        ),
      ),
    );
  }
}

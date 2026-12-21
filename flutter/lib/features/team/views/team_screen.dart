import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/router/routes.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/controllers/session_controller.dart';
import 'widgets/departments_tab.dart';
import 'widgets/members_tab.dart';

enum TeamTab {
  users,
  departments;

  static TeamTab parse(String? value) =>
      values.firstWhere((t) => t.name == value, orElse: () => users);
}

/// Team page: users and departments of the signed-in admin.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key, this.tab = TeamTab.users});

  final TeamTab tab;

  static const _tabPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.sm,
    vertical: AppSpacing.xs,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    final pad = context.screenSize == ScreenSize.compact
        ? AppSpacing.lg
        : AppSpacing.xxl;

    if (user != null && !user.isAdmin) {
      return const EmptyState(
        icon: LucideIcons.shieldAlert,
        title: 'Admins only',
        message: 'Ask your admin to manage the team.',
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Team',
                style: context.text.h2.copyWith(letterSpacing: -0.8),
              ),
              Gap.xs,
              Text(
                'Manage your users and the departments they belong to.',
                style: context.text.muted,
              ),
              Gap.xl,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: ShadTabs<TeamTab>(
                  value: tab,
                  onChanged: (t) => TeamRoute(tab: t.name).go(context),
                  tabs: const [
                    ShadTab(
                      value: TeamTab.users,
                      padding: _tabPadding,
                      child: Text('Users'),
                    ),
                    ShadTab(
                      value: TeamTab.departments,
                      padding: _tabPadding,
                      child: Text('Departments'),
                    ),
                  ],
                ),
              ),
              Gap.lg,
              switch (tab) {
                TeamTab.users => const MembersTab(),
                TeamTab.departments => const DepartmentsTab(),
              },
            ],
          ),
        ),
      ),
    );
  }
}

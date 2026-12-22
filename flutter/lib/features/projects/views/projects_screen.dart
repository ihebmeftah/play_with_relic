import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/router/routes.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/network/paged_response.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/info_note.dart';
import '../../../core/widgets/pager.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/permission.dart';
import '../../team/views/widgets/confirm_delete.dart';
import '../controllers/projects_controllers.dart';
import '../models/project.dart';
import '../models/project_requests.dart';
import 'widgets/project_card.dart';
import 'widgets/project_form_dialog.dart';

/// Projects of the workspace: search, status/priority filters, paginated
/// card grid, create/edit/delete (per permission). A member without
/// `projects.viewAll` sees the projects they lead or have tasks in.
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

/// Select value for "any" in the filters.
const _any = '';

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  int _page = 1;
  ProjectFilter _filter = const ProjectFilter();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _setFilter(ProjectFilter filter) => setState(() {
    _filter = filter;
    _page = 1;
  });

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _setFilter(
        ProjectFilter(
          status: _filter.status,
          priority: _filter.priority,
          search: value.trim().isEmpty ? null : value.trim(),
        ),
      );
    });
  }

  Future<void> _delete(Project project) async {
    final ok = await confirmDelete(
      context,
      title: 'Delete ${project.name}?',
      message:
          'The project and all of its tasks will be removed. This cannot be '
          'undone.',
    );
    if (!ok || !mounted) return;
    final toaster = ref.read(toasterProvider);
    final error = await ref
        .read(projectDeleteControllerProvider.notifier)
        .delete(project.id);
    if (error != null) {
      toaster.apiError(error);
    } else {
      toaster.success('${project.name} deleted');
    }
  }

  bool get _filtered =>
      _filter.status != null ||
      _filter.priority != null ||
      _filter.search != null;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider).value;
    final canCreate = user?.can(Permission.projectsCreate) ?? false;
    final canEdit = user?.can(Permission.projectsUpdate) ?? false;
    final canDelete = user?.can(Permission.projectsDelete) ?? false;
    final seesAll = user?.can(Permission.projectsViewAll) ?? false;

    // Watched so the (auto-dispose) controller lives through a delete.
    final deleting = ref.watch(projectDeleteControllerProvider).isLoading;
    final pageProvider = projectsProvider(page: _page, filter: _filter);
    final projects = ref.watch(pageProvider);
    final compact = context.screenSize == ScreenSize.compact;
    final pad = compact ? AppSpacing.lg : AppSpacing.xxl;

    // Deleting the last item of a later page leaves it empty: step back.
    if (projects case AsyncData(:final value)
        when value.data.isEmpty && _page > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _page = value.meta.totalPages);
      });
    }

    final newButton = canCreate
        ? ShadButton(
            leading: const Icon(LucideIcons.plus, size: 16),
            onPressed: () => showProjectDialog(context),
            child: const Text('New project'),
          )
        : null;

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Projects',
                        style: context.text.h2.copyWith(letterSpacing: -0.8),
                      ),
                      Gap.xs,
                      Text(
                        'Plan, prioritise and track your team\'s work.',
                        style: context.text.muted,
                      ),
                    ],
                  ),
                  ?newButton,
                ],
              ),
              if (!seesAll) ...[
                Gap.md,
                const InfoNote('Showing the projects you lead or work on.'),
              ],
              Gap.xl,
              _Toolbar(
                filter: _filter,
                compact: compact,
                onSearch: _onSearch,
                onFilter: _setFilter,
              ),
              Gap.lg,
              switch (projects) {
                AsyncData(:final value) when value.data.isEmpty => EmptyState(
                  icon: LucideIcons.folderKanban,
                  title: _filtered ? 'No matching projects' : 'No projects yet',
                  message: _filtered
                      ? 'Try another search or clear the filters.'
                      : canCreate
                      ? 'Create a project to start planning work.'
                      : 'Projects you lead or work on will show up here.',
                  action: _filtered ? null : newButton,
                ),
                AsyncData(:final value) => _ProjectGrid(
                  page: value,
                  compact: compact,
                  canEdit: canEdit,
                  canDelete: canDelete,
                  onEdit: (p) => showProjectDialog(context, project: p),
                  onDelete: deleting ? null : _delete,
                  onPage: (p) => setState(() => _page = p),
                ),
                AsyncError(:final error) => ErrorView.fromError(
                  error,
                  onRetry: () => ref.invalidate(pageProvider),
                ),
                _ => const Padding(
                  padding: EdgeInsets.all(AppSpacing.xxl),
                  child: LoadingView(message: 'Loading projects…'),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.filter,
    required this.compact,
    required this.onSearch,
    required this.onFilter,
  });

  final ProjectFilter filter;
  final bool compact;
  final ValueChanged<String> onSearch;
  final ValueChanged<ProjectFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final search = ShadInput(
      placeholder: const Text('Search projects'),
      leading: const Icon(LucideIcons.search, size: 16),
      onChanged: onSearch,
    );
    final status = ShadSelect<String>(
      initialValue: filter.status?.name ?? _any,
      minWidth: 160,
      onChanged: (v) => onFilter(
        ProjectFilter(
          status: ProjectStatus.selectable
              .where((s) => s.name == v)
              .firstOrNull,
          priority: filter.priority,
          search: filter.search,
        ),
      ),
      options: [
        const ShadOption(value: _any, child: Text('All statuses')),
        for (final s in ProjectStatus.selectable)
          ShadOption(value: s.name, child: Text(s.label)),
      ],
      selectedOptionBuilder: (context, v) => Text(
        ProjectStatus.selectable.where((s) => s.name == v).firstOrNull?.label ??
            'All statuses',
      ),
    );
    final priority = ShadSelect<String>(
      initialValue: filter.priority?.name ?? _any,
      minWidth: 160,
      onChanged: (v) => onFilter(
        ProjectFilter(
          status: filter.status,
          priority: ProjectPriority.selectable
              .where((p) => p.name == v)
              .firstOrNull,
          search: filter.search,
        ),
      ),
      options: [
        const ShadOption(value: _any, child: Text('All priorities')),
        for (final p in ProjectPriority.selectable)
          ShadOption(value: p.name, child: Text(p.label)),
      ],
      selectedOptionBuilder: (context, v) => Text(
        ProjectPriority.selectable
                .where((p) => p.name == v)
                .firstOrNull
                ?.label ??
            'All priorities',
      ),
    );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          search,
          Gap.md,
          Row(
            children: [
              Expanded(child: status),
              Gap.md,
              Expanded(child: priority),
            ],
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: search),
        Gap.md,
        status,
        Gap.md,
        priority,
      ],
    );
  }
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({
    required this.page,
    required this.compact,
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
    required this.onPage,
  });

  final PagedResponse<Project> page;
  final bool compact;
  final bool canEdit;
  final bool canDelete;
  final ValueChanged<Project> onEdit;
  final ValueChanged<Project>? onDelete;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final meta = page.meta;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpacing.lg;
            final columns = switch (constraints.maxWidth) {
              < 640 => 1,
              < 1000 => 2,
              _ => 3,
            };
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final p in page.data)
                  SizedBox(
                    width: width,
                    child: ProjectCard(
                      project: p,
                      onOpen: () => ProjectDetailRoute(id: p.id).go(context),
                      canEdit: canEdit,
                      canDelete: canDelete,
                      onEdit: () => onEdit(p),
                      onDelete: onDelete == null ? null : () => onDelete!(p),
                    ),
                  ),
              ],
            );
          },
        ),
        Gap.lg,
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Showing ${meta.firstItem}–${meta.lastItem} of ${meta.total}',
              style: context.text.muted,
            ),
            Pager(meta: meta, compact: compact, onPage: onPage),
          ],
        ),
      ],
    );
  }
}

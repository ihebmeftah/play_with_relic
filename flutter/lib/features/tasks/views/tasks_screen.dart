import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/widgets/info_note.dart';
import '../../auth/controllers/session_controller.dart';
import '../../auth/models/permission.dart';
import '../../projects/controllers/projects_controllers.dart';
import '../../projects/models/project.dart';
import '../models/task_requests.dart';
import 'widgets/task_board.dart';
import 'widgets/task_form_dialog.dart';

/// The workspace's tasks on one board, with or without a project. Scope:
/// all tasks, standalone tasks, or one project. A member without
/// `tasks.viewAll` sees the tasks assigned to them.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

/// Scope select values (project ids are positive).
const _allTasks = 0;
const _noProject = -1;

class _TasksScreenState extends ConsumerState<TasksScreen> {
  int _scope = _allTasks;
  String? _search;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _search = value.trim().isEmpty ? null : value.trim());
    });
  }

  TaskFilter get _filter => TaskFilter(
    projectId: _scope > 0 ? _scope : null,
    withoutProject: _scope == _noProject,
    search: _search,
  );

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider).value;
    final canCreate = user?.can(Permission.tasksCreate) ?? false;
    final canMove = user?.can(Permission.tasksUpdate) ?? false;
    final seesAll = user?.can(Permission.tasksViewAll) ?? false;

    final compact = context.screenSize == ScreenSize.compact;
    final pad = compact ? AppSpacing.lg : AppSpacing.xxl;
    final projects =
        ref.watch(projectOptionsProvider).value ?? const <Project>[];
    final projectId = _scope > 0 ? _scope : null;

    final search = ShadInput(
      placeholder: const Text('Search tasks'),
      leading: const Icon(LucideIcons.search, size: 16),
      onChanged: _onSearch,
    );
    String scopeLabel(int v) => switch (v) {
      _allTasks => 'All tasks',
      _noProject => 'Without project',
      _ => projects.where((p) => p.id == v).firstOrNull?.name ?? 'Project',
    };
    final scope = ShadSelect<int>(
      initialValue: _scope,
      minWidth: 200,
      onChanged: (v) => setState(() => _scope = v ?? _allTasks),
      options: [
        const ShadOption(value: _allTasks, child: Text('All tasks')),
        const ShadOption(value: _noProject, child: Text('Without project')),
        for (final p in projects) ShadOption(value: p.id, child: Text(p.name)),
      ],
      selectedOptionBuilder: (context, v) =>
          Text(scopeLabel(v), overflow: TextOverflow.ellipsis),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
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
                    'Tasks',
                    style: context.text.h2.copyWith(letterSpacing: -0.8),
                  ),
                  Gap.xs,
                  Text(
                    canMove
                        ? 'Drag cards between columns to update their status.'
                        : 'Track the status of your work.',
                    style: context.text.muted,
                  ),
                ],
              ),
              if (canCreate)
                ShadButton(
                  leading: const Icon(LucideIcons.plus, size: 16),
                  onPressed: () =>
                      showTaskDialog(context, projectId: projectId),
                  child: const Text('New task'),
                ),
            ],
          ),
          if (!seesAll) ...[
            Gap.md,
            const InfoNote('Showing the tasks assigned to you.'),
          ],
          Gap.xl,
          if (compact)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [search, Gap.md, scope],
            )
          else
            Row(
              children: [
                Expanded(child: search),
                Gap.md,
                scope,
              ],
            ),
          Gap.lg,
          TaskBoardView(
            filter: _filter,
            projectId: projectId,
            showProject: projectId == null,
          ),
        ],
      ),
    );
  }
}

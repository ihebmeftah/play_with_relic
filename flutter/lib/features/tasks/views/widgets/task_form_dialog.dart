import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form/app_text_field.dart';
import '../../../../core/widgets/form/server_form_errors.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../attachments/controllers/attachments_controllers.dart';
import '../../../attachments/views/widgets/attachments_field.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/permission.dart';
import '../../../projects/controllers/projects_controllers.dart';
import '../../../projects/models/project.dart';
import '../../../projects/models/project_requests.dart' show noneSelected;
import '../../../team/models/team_member.dart';
import '../../../team/views/widgets/confirm_delete.dart';
import '../../controllers/tasks_controllers.dart';
import '../../models/task.dart';
import '../../models/task_requests.dart';

/// Opens the create (no [task]) or edit dialog. On create, [status] and
/// [projectId] preselect the column and project (`null` = no project).
Future<void> showTaskDialog(
  BuildContext context, {
  Task? task,
  TaskStatus? status,
  int? projectId,
}) => showShadDialog<void>(
  context: context,
  builder: (_) =>
      TaskFormDialog(task: task, status: status, projectId: projectId),
);

final _dateFormat = DateFormat.yMMMd();

class TaskFormDialog extends ConsumerStatefulWidget {
  const TaskFormDialog({super.key, this.task, this.status, this.projectId});

  final Task? task;
  final TaskStatus? status;
  final int? projectId;

  @override
  ConsumerState<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends ConsumerState<TaskFormDialog>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {
    'title',
    'description',
    'status',
    'priority',
    'dueDate',
    'projectId',
    'assigneeId',
  };

  static final Validator _title = Validators.compose([
    Validators.required('Enter a task title'),
    (v) => v.trim().length > 200 ? 'Must be at most 200 characters' : null,
  ]);

  final _files = AttachmentsDraft();

  bool get _editing => widget.task != null;

  @override
  void dispose() {
    _files.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;

    final toaster = ref.read(toasterProvider);
    if (_files.recording) {
      toaster.info('Finish the recording first');
      return;
    }
    final request = TaskRequest.fromForm(form.value);
    final navigator = Navigator.of(context);
    final controller = ref.read(taskFormControllerProvider.notifier);
    final ok = _editing
        ? await controller.edit(
            widget.task!.id,
            request,
            files: _files.files,
            removed: _files.removed,
          )
        : await controller.create(request, files: _files.files);
    if (!ok) return;
    navigator.pop();
    toaster.success(_editing ? 'Task updated' : 'Task created');
  }

  Future<void> _delete() async {
    final task = widget.task!;
    final ok = await confirmDelete(
      context,
      title: 'Delete ${task.title}?',
      message: 'The task will be removed. This cannot be undone.',
    );
    if (!ok || !mounted) return;
    final toaster = ref.read(toasterProvider);
    final navigator = Navigator.of(context);
    final error = await ref
        .read(taskDeleteControllerProvider.notifier)
        .delete(task.id);
    if (error != null) {
      toaster.apiError(error);
      return;
    }
    navigator.pop();
    toaster.success('Task deleted');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(taskFormControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(error, toaster: ref.read(toasterProvider));
      }
    });
    final submitting = ref.watch(taskFormControllerProvider).isLoading;
    // Watched so the (auto-dispose) controller lives through a delete.
    final deleting = ref.watch(taskDeleteControllerProvider).isLoading;
    final busy = submitting || deleting;
    final user = ref.watch(sessionControllerProvider).value;
    final canDelete = _editing && (user?.can(Permission.tasksDelete) ?? false);
    // Opened to delete it, or to get its files: the fields are read-only.
    final canSave = !_editing || (user?.can(Permission.tasksUpdate) ?? false);
    final projects =
        ref.watch(projectOptionsProvider).value ?? const <Project>[];
    final members =
        ref.watch(leadOptionsProvider).value ?? const <TeamMember>[];
    final task = widget.task;
    final initialStatus = task?.status ?? widget.status ?? TaskStatus.todo;

    return ShadDialog(
      title: Text(
        !canSave
            ? 'Task details'
            : _editing
            ? 'Edit task'
            : 'New task',
      ),
      description: Text(
        !canSave
            ? 'You can read this task but not change it.'
            : _editing
            ? 'Update ${task!.title}.'
            : 'Add it to a project, or keep it as a standalone task.',
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      actions: [
        if (canDelete)
          LoadingButton(
            label: 'Delete',
            loadingLabel: 'Deleting…',
            icon: LucideIcons.trash2,
            variant: LoadingButtonVariant.destructive,
            loading: deleting,
            onPressed: submitting ? null : _delete,
          ),
        ShadButton.outline(
          onPressed: busy ? null : () => Navigator.of(context).pop(),
          child: Text(canSave ? 'Cancel' : 'Close'),
        ),
        if (canSave)
          LoadingButton(
            label: _editing ? 'Save' : 'Create task',
            loadingLabel: 'Saving…',
            loading: submitting,
            onPressed: deleting ? null : _submit,
          ),
      ],
      child: ShadForm(
        key: formKey,
        enabled: !busy && canSave,
        onChanged: clearServerErrors,
        initialValue: {'title': task?.title ?? ''},
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 440;
              Widget pair(Widget a, Widget b) => stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [a, Gap.lg, b],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: a),
                        Gap.md,
                        Expanded(child: b),
                      ],
                    );

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    id: 'title',
                    label: 'Title',
                    placeholder: 'Design the landing page',
                    leadingIcon: LucideIcons.squareCheckBig,
                    validator: _title,
                    autofocus: !_editing,
                  ),
                  Gap.lg,
                  ShadTextareaFormField(
                    id: 'description',
                    label: const Text('Description'),
                    placeholder: const Text('Details, links, acceptance…'),
                    initialValue: task?.description ?? '',
                    minHeight: 72,
                    validator: Validators.maxLength(2000),
                  ),
                  Gap.lg,
                  pair(
                    ShadSelectFormField<TaskStatus>(
                      id: 'status',
                      label: const Text('Status'),
                      initialValue: initialStatus == TaskStatus.unknown
                          ? TaskStatus.todo
                          : initialStatus,
                      minWidth: 0,
                      options: [
                        for (final s in TaskStatus.columns)
                          ShadOption(value: s, child: Text(s.label)),
                      ],
                      selectedOptionBuilder: (context, s) => Text(s.label),
                    ),
                    ShadSelectFormField<TaskPriority>(
                      id: 'priority',
                      label: const Text('Priority'),
                      initialValue: task?.priority == TaskPriority.unknown
                          ? TaskPriority.medium
                          : task?.priority ?? TaskPriority.medium,
                      minWidth: 0,
                      options: [
                        for (final p in TaskPriority.selectable)
                          ShadOption(value: p, child: Text(p.label)),
                      ],
                      selectedOptionBuilder: (context, p) => Text(p.label),
                    ),
                  ),
                  Gap.lg,
                  pair(
                    ShadSelectFormField<int>(
                      id: 'projectId',
                      label: const Text('Project'),
                      initialValue: _editing
                          ? task!.project?.id ?? noneSelected
                          : widget.projectId ?? noneSelected,
                      minWidth: 0,
                      options: [
                        const ShadOption(
                          value: noneSelected,
                          child: Text('No project'),
                        ),
                        for (final p in projects)
                          ShadOption(value: p.id, child: Text(p.name)),
                      ],
                      selectedOptionBuilder: (context, id) => Text(
                        projects.where((p) => p.id == id).firstOrNull?.name ??
                            (task?.project?.id == id
                                ? task?.project?.name
                                : null) ??
                            (id == noneSelected ? 'No project' : 'Project'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ShadSelectFormField<int>(
                      id: 'assigneeId',
                      label: const Text('Assignee'),
                      initialValue: task?.assignee?.id ?? noneSelected,
                      minWidth: 0,
                      options: [
                        const ShadOption(
                          value: noneSelected,
                          child: Text('Unassigned'),
                        ),
                        for (final u in members)
                          ShadOption(value: u.id, child: Text(u.name)),
                      ],
                      selectedOptionBuilder: (context, id) => Text(
                        members.where((u) => u.id == id).firstOrNull?.name ??
                            task?.assignee?.name ??
                            'Unassigned',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Gap.lg,
                  ShadDatePickerFormField(
                    id: 'dueDate',
                    label: const Text('Due date'),
                    initialValue: task?.dueDate,
                    placeholder: const Text('No due date'),
                    allowDeselection: true,
                    formatDate: _dateFormat.format,
                    width: double.infinity,
                  ),
                  Gap.lg,
                  AttachmentsField(
                    draft: _files,
                    saved: task?.attachments ?? const [],
                    allowVoice: true,
                    enabled: !busy,
                    readOnly: !canSave,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

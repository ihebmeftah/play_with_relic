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
import '../../../team/controllers/team_controllers.dart';
import '../../../team/models/department.dart';
import '../../../team/models/team_member.dart';
import '../../controllers/projects_controllers.dart';
import '../../models/project.dart';
import '../../models/project_requests.dart';

/// Opens the create (no [project]) or edit dialog.
Future<void> showProjectDialog(BuildContext context, {Project? project}) =>
    showShadDialog<void>(
      context: context,
      builder: (_) => ProjectFormDialog(project: project),
    );

final _dateFormat = DateFormat.yMMMd();

class ProjectFormDialog extends ConsumerStatefulWidget {
  const ProjectFormDialog({super.key, this.project});

  final Project? project;

  @override
  ConsumerState<ProjectFormDialog> createState() => _ProjectFormDialogState();
}

class _ProjectFormDialogState extends ConsumerState<ProjectFormDialog>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {
    'name',
    'description',
    'status',
    'priority',
    'startDate',
    'dueDate',
    'departmentId',
    'leadId',
  };

  static final Validator _name = Validators.compose([
    Validators.required('Enter a project name'),
    (v) => v.trim().length > 150 ? 'Must be at most 150 characters' : null,
  ]);

  final _files = AttachmentsDraft();

  bool get _editing => widget.project != null;

  @override
  void dispose() {
    _files.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;

    final request = ProjectRequest.fromForm(form.value);
    if (request.startDate != null &&
        request.dueDate != null &&
        request.dueDate!.isBefore(request.startDate!)) {
      setServerError('dueDate', 'Must be on or after the start date');
      return;
    }

    final toaster = ref.read(toasterProvider);
    final navigator = Navigator.of(context);
    final controller = ref.read(projectFormControllerProvider.notifier);
    final ok = _editing
        ? await controller.edit(
            widget.project!.id,
            request,
            files: _files.files,
            removed: _files.removed,
          )
        : await controller.create(request, files: _files.files);
    if (!ok) return;
    navigator.pop();
    toaster.success(_editing ? 'Project updated' : 'Project created');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(projectFormControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(error, toaster: ref.read(toasterProvider));
      }
    });
    final submitting = ref.watch(projectFormControllerProvider).isLoading;
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final leads = ref.watch(leadOptionsProvider).value ?? const <TeamMember>[];
    final project = widget.project;

    return ShadDialog(
      title: Text(_editing ? 'Edit project' : 'New project'),
      description: Text(
        _editing
            ? 'Update ${project!.name}.'
            : 'Plan the work, set dates and pick who leads it.',
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      actions: [
        ShadButton.outline(
          onPressed: submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        LoadingButton(
          label: _editing ? 'Save' : 'Create project',
          loadingLabel: 'Saving…',
          loading: submitting,
          onPressed: _submit,
        ),
      ],
      child: ShadForm(
        key: formKey,
        enabled: !submitting,
        onChanged: clearServerErrors,
        initialValue: {'name': project?.name ?? ''},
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
                    id: 'name',
                    label: 'Name',
                    placeholder: 'Website redesign',
                    leadingIcon: LucideIcons.folderKanban,
                    validator: _name,
                    autofocus: true,
                  ),
                  Gap.lg,
                  ShadTextareaFormField(
                    id: 'description',
                    label: const Text('Description'),
                    placeholder: const Text('What is this project about?'),
                    initialValue: project?.description ?? '',
                    minHeight: 72,
                    validator: Validators.maxLength(2000),
                  ),
                  Gap.lg,
                  pair(
                    ShadSelectFormField<ProjectStatus>(
                      id: 'status',
                      label: const Text('Status'),
                      initialValue: project?.status == ProjectStatus.unknown
                          ? ProjectStatus.planning
                          : project?.status ?? ProjectStatus.planning,
                      minWidth: 0,
                      options: [
                        for (final s in ProjectStatus.selectable)
                          ShadOption(value: s, child: Text(s.label)),
                      ],
                      selectedOptionBuilder: (context, s) => Text(s.label),
                    ),
                    ShadSelectFormField<ProjectPriority>(
                      id: 'priority',
                      label: const Text('Priority'),
                      initialValue: project?.priority == ProjectPriority.unknown
                          ? ProjectPriority.medium
                          : project?.priority ?? ProjectPriority.medium,
                      minWidth: 0,
                      options: [
                        for (final p in ProjectPriority.selectable)
                          ShadOption(value: p, child: Text(p.label)),
                      ],
                      selectedOptionBuilder: (context, p) => Text(p.label),
                    ),
                  ),
                  Gap.lg,
                  pair(
                    ShadDatePickerFormField(
                      id: 'startDate',
                      label: const Text('Start date'),
                      initialValue: project?.startDate,
                      placeholder: const Text('No start date'),
                      allowDeselection: true,
                      formatDate: _dateFormat.format,
                      width: double.infinity,
                    ),
                    ShadDatePickerFormField(
                      id: 'dueDate',
                      label: const Text('Due date'),
                      initialValue: project?.dueDate,
                      placeholder: const Text('No due date'),
                      allowDeselection: true,
                      formatDate: _dateFormat.format,
                      width: double.infinity,
                    ),
                  ),
                  Gap.lg,
                  pair(
                    ShadSelectFormField<int>(
                      id: 'departmentId',
                      label: const Text('Department'),
                      initialValue: project?.department?.id ?? noneSelected,
                      minWidth: 0,
                      options: [
                        const ShadOption(
                          value: noneSelected,
                          child: Text('No department'),
                        ),
                        for (final d in departments)
                          ShadOption(value: d.id, child: Text(d.name)),
                      ],
                      selectedOptionBuilder: (context, id) => Text(
                        departments
                                .where((d) => d.id == id)
                                .firstOrNull
                                ?.name ??
                            project?.department?.name ??
                            'No department',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ShadSelectFormField<int>(
                      id: 'leadId',
                      label: const Text('Lead'),
                      initialValue: project?.lead?.id ?? noneSelected,
                      minWidth: 0,
                      options: [
                        const ShadOption(
                          value: noneSelected,
                          child: Text('No lead'),
                        ),
                        for (final u in leads)
                          ShadOption(value: u.id, child: Text(u.name)),
                      ],
                      selectedOptionBuilder: (context, id) => Text(
                        leads.where((u) => u.id == id).firstOrNull?.name ??
                            project?.lead?.name ??
                            'No lead',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Gap.lg,
                  AttachmentsField(
                    draft: _files,
                    saved: project?.attachments ?? const [],
                    enabled: !submitting,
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

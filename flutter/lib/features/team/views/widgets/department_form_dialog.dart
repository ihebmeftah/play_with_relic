import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form/app_text_field.dart';
import '../../../../core/widgets/form/server_form_errors.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../controllers/team_controllers.dart';
import '../../models/department.dart';
import '../../models/team_requests.dart';

/// Opens the create (no [department]) or edit dialog.
Future<void> showDepartmentDialog(
  BuildContext context, {
  Department? department,
}) => showShadDialog<void>(
  context: context,
  builder: (_) => DepartmentFormDialog(department: department),
);

class DepartmentFormDialog extends ConsumerStatefulWidget {
  const DepartmentFormDialog({super.key, this.department});

  final Department? department;

  @override
  ConsumerState<DepartmentFormDialog> createState() =>
      _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends ConsumerState<DepartmentFormDialog>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {'name', 'description'};

  bool get _editing => widget.department != null;

  static final Validator _name = Validators.compose([
    Validators.required('Enter a name'),
    Validators.maxLength(100),
  ]);

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;

    final toaster = ref.read(toasterProvider);
    final navigator = Navigator.of(context);
    final controller = ref.read(departmentFormControllerProvider.notifier);
    final request = DepartmentRequest.fromForm(form.value);
    final ok = _editing
        ? await controller.edit(widget.department!.id, request)
        : await controller.create(request);
    if (!ok) return;
    navigator.pop();
    toaster.success(_editing ? 'Department updated' : 'Department created');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(departmentFormControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(
          error,
          toaster: ref.read(toasterProvider),
          overrides: (e) {
            if (e.kind != ApiErrorKind.conflict) return false;
            setServerError('name', 'A department with this name exists');
            return true;
          },
        );
      }
    });
    final submitting = ref.watch(departmentFormControllerProvider).isLoading;
    final department = widget.department;

    return ShadDialog(
      title: Text(_editing ? 'Edit department' : 'Add department'),
      description: const Text('Group your users, e.g. Engineering or Sales.'),
      constraints: const BoxConstraints(maxWidth: 480),
      actions: [
        ShadButton.outline(
          onPressed: submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        LoadingButton(
          label: _editing ? 'Save' : 'Create department',
          loadingLabel: 'Saving…',
          loading: submitting,
          onPressed: _submit,
        ),
      ],
      child: ShadForm(
        key: formKey,
        enabled: !submitting,
        onChanged: clearServerErrors,
        initialValue: {
          'name': department?.name ?? '',
          'description': department?.description ?? '',
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                id: 'name',
                label: 'Name',
                placeholder: 'Engineering',
                leadingIcon: LucideIcons.building2,
                validator: _name,
                autofocus: true,
                onSubmitted: (_) => _submit(),
              ),
              Gap.lg,
              ShadTextareaFormField(
                id: 'description',
                label: const Text('Description (optional)'),
                placeholder: const Text('What does this department do?'),
                validator: Validators.maxLength(500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

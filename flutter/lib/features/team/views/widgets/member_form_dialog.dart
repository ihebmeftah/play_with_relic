import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form/app_text_field.dart';
import '../../../../core/widgets/form/email_field.dart';
import '../../../../core/widgets/form/password_field.dart';
import '../../../../core/widgets/form/server_form_errors.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/permission.dart';
import '../../controllers/team_controllers.dart';
import '../../models/department.dart';
import '../../models/team_member.dart';
import '../../models/team_requests.dart';

/// Opens the create (no [member]) or edit dialog.
Future<void> showMemberDialog(BuildContext context, {TeamMember? member}) =>
    showShadDialog<void>(
      context: context,
      builder: (_) => MemberFormDialog(member: member),
    );

class MemberFormDialog extends ConsumerStatefulWidget {
  const MemberFormDialog({super.key, this.member});

  final TeamMember? member;

  @override
  ConsumerState<MemberFormDialog> createState() => _MemberFormDialogState();
}

class _MemberFormDialogState extends ConsumerState<MemberFormDialog>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {'name', 'email', 'password', 'departmentId'};

  bool get _editing => widget.member != null;

  /// The permission checkboxes (admin only); a new member starts with the
  /// API's defaults.
  late final Set<Permission> _permissions = {
    ...?widget.member?.grants,
    if (widget.member == null) ...Permission.defaults,
  };

  /// Only the admin may set permissions (the API answers 403 otherwise).
  bool get _admin =>
      ref.read(sessionControllerProvider).value?.isAdmin ?? false;

  /// Edit: blank = keep the current password.
  static String? _optionalPassword(String v) =>
      v.isEmpty ? null : Validators.newPassword(v);

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;

    final toaster = ref.read(toasterProvider);
    final navigator = Navigator.of(context);
    final controller = ref.read(memberFormControllerProvider.notifier);
    final permissions = _admin ? _permissions : null;
    final ok = _editing
        ? await controller.edit(
            widget.member!.id,
            UpdateMemberRequest.fromForm(form.value, permissions: permissions),
          )
        : await controller.create(
            CreateMemberRequest.fromForm(form.value, permissions: permissions),
          );
    if (!ok) return;
    navigator.pop();
    toaster.success(_editing ? 'User updated' : 'User created');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(memberFormControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(error, toaster: ref.read(toasterProvider));
      }
    });
    final submitting = ref.watch(memberFormControllerProvider).isLoading;
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final member = widget.member;
    final admin = ref.watch(
      sessionControllerProvider.select((s) => s.value?.isAdmin ?? false),
    );

    return ShadDialog(
      title: Text(_editing ? 'Edit user' : 'Add user'),
      description: Text(
        _editing
            ? 'Update ${member!.name}\'s details.'
            : 'They can sign in with this email and password.',
      ),
      constraints: const BoxConstraints(maxWidth: 480),
      scrollable: true,
      actions: [
        ShadButton.outline(
          onPressed: submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        LoadingButton(
          label: _editing ? 'Save' : 'Create user',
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
          'name': member?.name ?? '',
          'email': member?.email ?? '',
          'departmentId': member?.departmentId ?? noDepartment,
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                id: 'name',
                label: 'Full name',
                placeholder: 'Ada Lovelace',
                leadingIcon: LucideIcons.user,
                validator: Validators.name,
                autofocus: true,
              ),
              Gap.lg,
              const EmailField(),
              Gap.lg,
              PasswordField(
                label: _editing ? 'New password' : 'Password',
                isNewPassword: true,
                validator: _editing
                    ? _optionalPassword
                    : Validators.newPassword,
                trailingLabel: _editing
                    ? Text('Leave blank to keep', style: context.text.muted)
                    : null,
                onSubmitted: (_) => _submit(),
              ),
              Gap.lg,
              ShadSelectFormField<int>(
                id: 'departmentId',
                label: const Text('Department'),
                initialValue: member?.departmentId ?? noDepartment,
                minWidth: 280,
                options: [
                  const ShadOption(
                    value: noDepartment,
                    child: Text('No department'),
                  ),
                  for (final d in departments)
                    ShadOption(value: d.id, child: Text(d.name)),
                ],
                selectedOptionBuilder: (context, id) => Text(
                  departments.where((d) => d.id == id).firstOrNull?.name ??
                      'No department',
                ),
              ),
              if (admin) ...[
                Gap.xl,
                _PermissionsSection(
                  selected: _permissions,
                  enabled: !submitting,
                  onChanged: (p, on) => setState(
                    () => on ? _permissions.add(p) : _permissions.remove(p),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Grouped checkboxes: what the member may do besides their own tasks.
class _PermissionsSection extends StatelessWidget {
  const _PermissionsSection({
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final Set<Permission> selected;
  final bool enabled;
  final void Function(Permission permission, bool on) onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Permissions', style: context.text.small),
        Gap.xs,
        Text(
          'Without "See all", they only see the projects they lead or work '
          'on and the tasks assigned to them.',
          style: context.text.muted,
        ),
        for (final group in PermissionGroup.values) ...[
          Gap.md,
          Text(
            group.title,
            style: context.text.small.copyWith(
              color: context.colors.mutedForeground,
            ),
          ),
          Gap.xs,
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              for (final p in group.permissions)
                ShadCheckbox(
                  key: ValueKey('permission-${p.key}'),
                  value: selected.contains(p),
                  enabled: enabled,
                  onChanged: (on) => onChanged(p, on),
                  label: Text(p.label),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form/password_field.dart';
import '../../../../core/widgets/form/server_form_errors.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../controllers/settings_controllers.dart';
import '../../models/settings_requests.dart';

/// Change password: current + new + confirm. Other devices are signed out
/// by the server.
class PasswordSection extends ConsumerStatefulWidget {
  const PasswordSection({super.key});

  @override
  ConsumerState<PasswordSection> createState() => _PasswordSectionState();
}

class _PasswordSectionState extends ConsumerState<PasswordSection>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {'currentPassword', 'newPassword'};

  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;
    final toaster = ref.read(toasterProvider);
    final ok = await ref
        .read(passwordFormControllerProvider.notifier)
        .submit(ChangePasswordRequest.fromForm(form.value));
    if (!ok || !mounted) return;
    for (final c in [_current, _new, _confirm]) {
      c.clear();
    }
    toaster.success(
      'Password changed',
      description: 'Your other devices were signed out.',
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(passwordFormControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(error, toaster: ref.read(toasterProvider));
      }
    });
    final submitting = ref.watch(passwordFormControllerProvider).isLoading;

    return ShadCard(
      title: const Text('Change password'),
      description: const Text(
        'You stay signed in here; every other device is signed out.',
      ),
      child: ShadForm(
        key: formKey,
        enabled: !submitting,
        onChanged: clearServerErrors,
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                id: 'currentPassword',
                label: 'Current password',
                controller: _current,
                textInputAction: TextInputAction.next,
                validator: Validators.loginPassword,
              ),
              Gap.lg,
              PasswordField(
                id: 'newPassword',
                label: 'New password',
                controller: _new,
                isNewPassword: true,
                showStrength: true,
                textInputAction: TextInputAction.next,
                validator: Validators.compose([
                  Validators.newPassword,
                  (v) => v.isNotEmpty && v == _current.text
                      ? 'Choose a password different from the current one'
                      : null,
                ]),
              ),
              Gap.lg,
              PasswordField(
                id: 'confirmPassword',
                label: 'Confirm new password',
                controller: _confirm,
                isNewPassword: true,
                validator: Validators.compose([
                  Validators.required('Confirm your new password'),
                  Validators.matches(() => _new.text, "Passwords don't match"),
                ]),
                onSubmitted: (_) => _submit(),
              ),
              Gap.xl,
              Align(
                alignment: Alignment.centerRight,
                child: LoadingButton(
                  label: 'Update password',
                  loadingLabel: 'Updating…',
                  loading: submitting,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/router/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/form/app_text_field.dart';
import '../../../core/widgets/form/email_field.dart';
import '../../../core/widgets/form/password_field.dart';
import '../../../core/widgets/form/server_form_errors.dart';
import '../../../core/widgets/loading_button.dart';
import '../controllers/register_controller.dart';
import '../models/auth_requests.dart';
import 'widgets/auth_layout.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {'name', 'email', 'password'};
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;

    final toaster = ref.read(toasterProvider);
    final ok = await ref
        .read(registerControllerProvider.notifier)
        .submit(RegisterRequest.fromForm(form.value));
    if (ok) {
      toaster.success(
        'Account created',
        description: 'Your workspace is ready.',
      );
    }
  }

  bool _handleSpecialCases(ApiException e) {
    switch (e.kind) {
      case ApiErrorKind.conflict:
        setServerError('email', 'This email is already registered');
        return true;
      case ApiErrorKind.unauthorized || ApiErrorKind.forbidden:
        // The Relic API only lets admins create accounts.
        ref
            .read(toasterProvider)
            .warning(
              'Sign-up is invite-only',
              description:
                  'Ask a workspace admin to create your account, then sign in.',
            );
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(registerControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(
          error,
          toaster: ref.read(toasterProvider),
          overrides: _handleSpecialCases,
        );
      }
    });
    final submitting = ref.watch(registerControllerProvider).isLoading;

    return AuthLayout(
      title: 'Create your account',
      subtitle: 'Start organizing work in minutes. No credit card needed.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('Already have an account?', style: context.text.muted),
          ShadButton.link(
            onPressed: () => const LoginRoute().go(context),
            child: const Text('Sign in'),
          ),
        ],
      ),
      child: AutofillGroup(
        child: ShadForm(
          key: formKey,
          enabled: !submitting,
          onChanged: clearServerErrors,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                id: 'name',
                label: 'Full name',
                placeholder: 'Ada Lovelace',
                leadingIcon: LucideIcons.user,
                validator: Validators.name,
                autofillHints: const [AutofillHints.name],
                autofocus: true,
              ),
              Gap.lg,
              const EmailField(),
              Gap.lg,
              PasswordField(
                controller: _password,
                validator: Validators.newPassword,
                showStrength: true,
                isNewPassword: true,
                textInputAction: TextInputAction.next,
              ),
              Gap.lg,
              PasswordField(
                id: 'confirmPassword',
                label: 'Confirm password',
                isNewPassword: true,
                validator: Validators.compose([
                  Validators.required('Confirm your password'),
                  Validators.matches(
                    () => _password.text,
                    "Passwords don't match",
                  ),
                ]),
                onSubmitted: (_) => _submit(),
              ),
              Gap.xl,
              LoadingButton(
                label: 'Create account',
                loadingLabel: 'Creating account…',
                icon: LucideIcons.userPlus,
                loading: submitting,
                expand: true,
                onPressed: _submit,
              ),
              Gap.md,
              Text(
                'Use 8–72 characters for your password.',
                textAlign: TextAlign.center,
                style: context.text.muted.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

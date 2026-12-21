import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/di/core_providers.dart';
import '../../../app/router/routes.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/theme_extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/form/email_field.dart';
import '../../../core/widgets/form/password_field.dart';
import '../../../core/widgets/form/server_form_errors.dart';
import '../../../core/widgets/loading_button.dart';
import '../controllers/login_controller.dart';
import '../models/auth_requests.dart';
import 'widgets/auth_layout.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {'email', 'password'};

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;

    final toaster = ref.read(toasterProvider);
    final ok = await ref
        .read(loginControllerProvider.notifier)
        .submit(LoginRequest.fromForm(form.value));
    // Navigation happens in the router (session changed).
    if (ok) toaster.success('Welcome back!');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(loginControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(
          error,
          toaster: ref.read(toasterProvider),
          overrides: (e) {
            if (e.kind != ApiErrorKind.unauthorized) return false;
            setServerError('password', 'Invalid email or password');
            return true;
          },
        );
      }
    });
    final submitting = ref.watch(loginControllerProvider).isLoading;

    return AuthLayout(
      title: 'Welcome back',
      subtitle: 'Sign in to your workspace to pick up where you left off.',
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text("Don't have an account?", style: context.text.muted),
          ShadButton.link(
            onPressed: () => const RegisterRoute().go(context),
            child: const Text('Create one'),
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
              const EmailField(autofocus: true),
              Gap.lg,
              PasswordField(
                validator: Validators.loginPassword,
                onSubmitted: (_) => _submit(),
              ),
              Gap.xl,
              LoadingButton(
                label: 'Sign in',
                loadingLabel: 'Signing in…',
                icon: LucideIcons.logIn,
                loading: submitting,
                expand: true,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

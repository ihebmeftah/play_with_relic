import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../app/di/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/form/app_text_field.dart';
import '../../../../core/widgets/form/email_field.dart';
import '../../../../core/widgets/form/server_form_errors.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../auth/controllers/session_controller.dart';
import '../../../auth/models/user.dart';
import '../../../home/views/widgets/user_menu.dart';
import '../../controllers/settings_controllers.dart';
import '../../models/settings_requests.dart';

/// Photo + name/email of the signed-in account.
class ProfileSection extends ConsumerWidget {
  const ProfileSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider).value;
    if (user == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PhotoCard(user: user),
        Gap.lg,
        // Re-created for another account so the form starts from its values.
        _DetailsCard(key: ValueKey(user.id), user: user),
      ],
    );
  }
}

class _PhotoCard extends ConsumerWidget {
  const _PhotoCard({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(avatarControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        ref
            .read(toasterProvider)
            .apiError(error, title: "Couldn't update your photo");
      }
    });
    final action = ref.watch(avatarControllerProvider).value;
    final controller = ref.read(avatarControllerProvider.notifier);
    final toaster = ref.read(toasterProvider);
    final busy =
        action == AvatarAction.uploading || action == AvatarAction.removing;

    return ShadCard(
      title: const Text('Profile photo'),
      description: const Text('PNG, JPEG, WebP or GIF, up to 2 MB.'),
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            UserAvatar(user: user, size: 72),
            LoadingButton(
              label: user.avatarUrl == null ? 'Upload photo' : 'Change photo',
              loadingLabel: 'Uploading…',
              icon: LucideIcons.upload,
              variant: LoadingButtonVariant.outline,
              loading: action == AvatarAction.uploading,
              onPressed: busy
                  ? null
                  : () async {
                      if (await controller.pickAndUpload()) {
                        toaster.success('Photo updated');
                      }
                    },
            ),
            if (user.avatarUrl != null)
              LoadingButton(
                label: 'Remove',
                loadingLabel: 'Removing…',
                icon: LucideIcons.trash2,
                variant: LoadingButtonVariant.ghost,
                loading: action == AvatarAction.removing,
                onPressed: busy
                    ? null
                    : () async {
                        if (await controller.remove()) {
                          toaster.success('Photo removed');
                        }
                      },
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailsCard extends ConsumerStatefulWidget {
  const _DetailsCard({super.key, required this.user});

  final User user;

  @override
  ConsumerState<_DetailsCard> createState() => _DetailsCardState();
}

class _DetailsCardState extends ConsumerState<_DetailsCard>
    with ServerFormErrors {
  @override
  final formKey = GlobalKey<ShadFormState>();
  @override
  final serverFieldIds = const {'name', 'email'};

  Future<void> _submit() async {
    clearServerErrors();
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;
    final toaster = ref.read(toasterProvider);
    final ok = await ref
        .read(profileFormControllerProvider.notifier)
        .submit(ProfileRequest.fromForm(form.value));
    if (ok) toaster.success('Profile updated');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(profileFormControllerProvider, (_, next) {
      if (next case AsyncError(:final error)) {
        showSubmitError(error, toaster: ref.read(toasterProvider));
      }
    });
    final submitting = ref.watch(profileFormControllerProvider).isLoading;

    return ShadCard(
      title: const Text('Personal details'),
      description: Text(
        widget.user.isAdmin
            ? 'Your name and the email you sign in with.'
            : 'Your name and the email you sign in with. Your admin sees '
                  'these too.',
      ),
      child: ShadForm(
        key: formKey,
        enabled: !submitting,
        onChanged: clearServerErrors,
        initialValue: {'name': widget.user.name, 'email': widget.user.email},
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                id: 'name',
                label: 'Full name',
                placeholder: 'Ada Lovelace',
                leadingIcon: LucideIcons.user,
                validator: Validators.name,
              ),
              Gap.lg,
              EmailField(onSubmitted: (_) => _submit()),
              Gap.xl,
              Align(
                alignment: Alignment.centerRight,
                child: LoadingButton(
                  label: 'Save changes',
                  loadingLabel: 'Saving…',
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

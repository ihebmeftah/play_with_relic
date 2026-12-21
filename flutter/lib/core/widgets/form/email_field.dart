import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../utils/validators.dart';
import 'app_text_field.dart';

/// Email input with API-aligned validation. Form key: `email`.
class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    this.id = 'email',
    this.label = 'Email',
    this.autofocus = false,
    this.onSubmitted,
  });

  final String id;
  final String label;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      id: id,
      label: label,
      placeholder: 'you@company.com',
      leadingIcon: LucideIcons.mail,
      validator: Validators.emailAddress,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email, AutofillHints.username],
      autofocus: autofocus,
      onSubmitted: onSubmitted,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
    );
  }
}

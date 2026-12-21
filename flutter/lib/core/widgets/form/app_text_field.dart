import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../theme/theme_extensions.dart';
import '../../utils/validators.dart';

/// Labeled text field for a `ShadForm`. The [id] is the form value key and
/// should equal the API's JSON key, so server 422 errors can be shown on
/// the field with `ShadFormState.setFieldError(id, message)`.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.id,
    required this.label,
    this.placeholder,
    this.validator,
    this.leadingIcon,
    this.trailing,
    this.description,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscureText = false,
    this.autofocus = false,
    this.enabled = true,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
  });

  final String id;
  final String label;
  final String? placeholder;
  final Validator? validator;
  final IconData? leadingIcon;
  final Widget? trailing;
  final Widget? description;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final bool autofocus;
  final bool enabled;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return ShadInputFormField(
      id: id,
      label: Text(label),
      placeholder: placeholder == null ? null : Text(placeholder!),
      validator: validator,
      leading: leadingIcon == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                leadingIcon,
                size: 16,
                color: context.colors.mutedForeground,
              ),
            ),
      trailing: trailing,
      description: description,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      obscureText: obscureText,
      autofocus: autofocus,
      autocorrect: false,
      enabled: enabled,
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      inputFormatters: inputFormatters,
    );
  }
}

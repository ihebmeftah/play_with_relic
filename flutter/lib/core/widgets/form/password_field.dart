import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../theme/app_spacing.dart';
import '../../theme/theme_extensions.dart';
import '../../utils/validators.dart';
import 'app_text_field.dart';

/// Password input with a show/hide toggle and an optional strength meter.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.id = 'password',
    this.label = 'Password',
    this.placeholder = '••••••••',
    this.validator,
    this.showStrength = false,
    this.isNewPassword = false,
    this.controller,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.trailingLabel,
  });

  final String id;
  final String label;
  final String placeholder;
  final Validator? validator;

  /// Show a 4-step strength bar under the field.
  final bool showStrength;

  /// Hints the browser's password manager (new vs. current password).
  final bool isNewPassword;
  final TextEditingController? controller;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Optional widget next to the label row (e.g. "Forgot password?").
  final Widget? trailingLabel;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;
  int _strength = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          id: widget.id,
          label: widget.label,
          placeholder: widget.placeholder,
          leadingIcon: LucideIcons.lock,
          validator: widget.validator,
          obscureText: _obscured,
          controller: widget.controller,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: widget.textInputAction,
          autofillHints: [
            widget.isNewPassword
                ? AutofillHints.newPassword
                : AutofillHints.password,
          ],
          onSubmitted: widget.onSubmitted,
          onChanged: widget.showStrength
              ? (v) => setState(() => _strength = passwordStrength(v))
              : null,
          trailing: ShadIconButton.ghost(
            width: 28,
            height: 28,
            iconSize: 16,
            icon: Icon(_obscured ? LucideIcons.eye : LucideIcons.eyeOff),
            onPressed: () => setState(() => _obscured = !_obscured),
          ),
        ),
        if (widget.showStrength) ...[
          Gap.sm,
          _StrengthMeter(strength: _strength),
        ],
      ],
    );
  }
}

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.strength});

  final int strength;

  static const _labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (strength) {
      1 => colors.destructive,
      2 => colors.warning,
      3 => colors.info,
      _ => colors.success,
    };
    return Row(
      children: [
        for (var i = 1; i <= 4; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4,
              decoration: BoxDecoration(
                color: i <= strength ? color : colors.muted,
                borderRadius: AppRadius.pill,
              ),
            ),
          ),
          if (i < 4) Gap.xs,
        ],
        Gap.sm,
        SizedBox(
          width: 44,
          child: Text(
            _labels[strength],
            textAlign: TextAlign.end,
            style: context.text.muted.copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

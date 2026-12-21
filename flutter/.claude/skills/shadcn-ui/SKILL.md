---
name: shadcn-ui
description: Verified quick reference for shadcn_ui 0.61 (Flutter) plus this project's UI kit (theme tokens, reusable widgets, form + toast patterns). Use before writing or changing any screen, widget, form, toast, dialog, popover or theme code in the taskflow Flutter app, instead of guessing APIs.
---

# shadcn_ui 0.61 + taskflow UI kit

Docs: <https://mariuti.com/flutter-shadcn-ui/>. Source of truth when unsure: use `rip_grep_packages` / `read_package_uris` (dart MCP) on `package:shadcn_ui/src/components/<name>.dart`.

## Imports

```dart
import 'package:flutter/widgets.dart';      // REQUIRED: shadcn_ui doesn't re-export widgets
import 'package:shadcn_ui/shadcn_ui.dart';  // also exports LucideIcons, flutter_animate, intl (DateFormat)
```

## Project tokens (use these, never raw values)

| Need | Use |
| --- | --- |
| colors | `context.colors.primary/background/card/border/muted/mutedForeground/destructive/accent` + `.success .warning .info` |
| text | `context.text.h1 h2 h3 h4 p lead large small muted` (`.copyWith(...)`) |
| spacing | `AppSpacing.xs..xxxl` (4-pt), gaps `Gap.xs..xxxl` |
| radius | `AppRadius.sm/md/lg/xl`, `AppRadius.card/control/pill` |
| brand | `AppColors.brandGradient`, `AppLogo` |
| layout | `context.screenSize` → `ScreenSize.compact (<720) / medium / expanded (≥1200)` |
| dark mode | `context.isDark`, `ThemeToggle` |

Theme is built in `core/theme/app_theme.dart` (Zinc + indigo primary, custom semantic colors in `ShadColorScheme.custom`).

## Reusable widgets (`lib/core/widgets/`)

- `LoadingButton(label, onPressed, loading:, icon:, variant: primary|secondary|outline|destructive|ghost, expand:)`
- `ErrorView(title, message, onRetry)` / `ErrorView.fromError(error, onRetry:)`, `EmptyState(title, message, icon, action)`, `LoadingView(message)`
- `AppSpinner(size)`, `AppLogo(size, showName, onDark)`
- Forms: `AppTextField(id, label, placeholder, validator, leadingIcon, ...)`, `EmailField()`, `PasswordField(validator, showStrength, isNewPassword, controller)`, mixin `ServerFormErrors`
- Feature widgets worth reusing: `HealthIndicator`, `UserAvatar`, `RoleBadge`, `StatCard`

## Components (verified signatures)

```dart
// Buttons
ShadButton(onPressed:, leading: Icon(...), child: Text(...))   // .secondary .outline .destructive .ghost .link
  // width:, height:, size: ShadButtonSize.sm|lg, expands: true (fill width with a Row child; don't use Expanded)
ShadIconButton.ghost(icon: Icon(LucideIcons.x), onPressed:, iconSize: 16, width: 32, height: 32)

// Card
ShadCard(title: Text(...), description: Text(...), footer:, padding:, child: ...)

// Badge
ShadBadge(child: Text('Admin'))   // .secondary .outline .destructive

// Form
final formKey = GlobalKey<ShadFormState>();
ShadForm(key: formKey, enabled: !submitting, onChanged: clearServerErrors, child: Column(children: [
  ShadInputFormField(id: 'email', label: Text('Email'), placeholder: Text('...'),
    validator: (v) => ..., leading:, trailing:, obscureText:, keyboardType:, autofillHints:, onSubmitted:),
]));
formKey.currentState!.saveAndValidate();      // bool
formKey.currentState!.value;                  // Map<String, dynamic> keyed by id
formKey.currentState!.setFieldError('email', 'msg');   // sticks until set to null!
// Other fields: ShadCheckboxFormField, ShadSwitchFormField, ShadSelectFormField, ShadTextareaFormField, ShadDatePickerFormField, ShadRadioGroupFormField

// Popover (menus): use instead of dropdown
final c = ShadPopoverController();   // dispose it
ShadPopover(controller: c, popover: (context) => ..., padding: EdgeInsets.zero,
  anchor: const ShadAnchorAuto(followerAnchor: Alignment.topRight, targetAnchor: Alignment.bottomRight),
  child: ShadButton.ghost(onPressed: c.toggle, child: ...));

// Tooltip
ShadTooltip(builder: (_) => const Text('Hint'), child: ...)

// Sheet / Dialog
showShadSheet(context: context, side: ShadSheetSide.left, builder: (_) => ShadSheet(child: ...));
showShadDialog(context: context, builder: (_) => ShadDialog(title: Text(...), actions: [...], child: ...));
// ShadDialog.alert for confirmations (destructive actions only; never for errors)

// Separator
const ShadSeparator.horizontal(margin: EdgeInsets.zero)

// Animations (flutter_animate is re-exported)
widget.animate().fadeIn(duration: 250.ms).slideY(begin: 0.1)
```

Other components available: Accordion, Alert, Avatar (`ShadAvatar(src, placeholder:)`), Breadcrumb, Calendar, Checkbox, ContextMenu, DatePicker, InputOTP, Menubar, Progress, RadioGroup, Resizable, Select (with search), Slider, Switch, Table, Tabs, Textarea, TimePicker, Toggle(Group).

## Toasts: always through `AppToaster`

```dart
final toaster = ref.read(toasterProvider);   // in widgets/controllers; getIt<AppToaster>() elsewhere
toaster.success('Saved');  toaster.info(...);  toaster.warning(..., actionLabel:, onAction:);
toaster.error('Title', description: '...', actionLabel: 'Retry', onAction: retry);
toaster.apiError(error, onRetry: retry);     // picks title/message from ApiException
```

Grab `toaster` **before** an `await` if the widget may be gone afterwards (e.g. after sign-in redirects).

## Non-blocking error UX checklist

- Failed region → `ErrorView` with retry, rest of the page usable.
- Failed action → toast (with Retry if idempotent); form stays filled and editable.
- 422 → inline field errors via `ServerFormErrors.showSubmitError`.
- Only the submitting button is disabled; no modal spinners or overlays.
- Check 390px width (widget test) and both themes.

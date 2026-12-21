import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../feedback/app_toaster.dart';
import '../../network/api_exception.dart';

/// Shows server-side errors (422 `details`, 401, 409, ...) on a `ShadForm`
/// and clears them again.
///
/// `ShadFormState.setFieldError` errors stick until cleared, and a field
/// with one always fails `validate()`. Without clearing, the user could
/// never re-submit. Use this mixin:
///
/// ```dart
/// ShadForm(key: formKey, onChanged: clearServerErrors, ...)
/// // in submit: clearServerErrors(); if (!form.saveAndValidate()) return;
/// // on failure: showSubmitError(error, toaster: ...);
/// ```
mixin ServerFormErrors<T extends StatefulWidget> on State<T> {
  GlobalKey<ShadFormState> get formKey;

  /// Field ids (= API JSON keys) that may receive server errors.
  Set<String> get serverFieldIds;

  final _fieldsWithError = <String>{};

  void setServerError(String id, String message) {
    final form = formKey.currentState;
    if (form == null || !serverFieldIds.contains(id)) return;
    form.setFieldError(id, message);
    _fieldsWithError.add(id);
  }

  void clearServerErrors() {
    if (_fieldsWithError.isEmpty) return;
    final form = formKey.currentState;
    for (final id in _fieldsWithError) {
      form?.setFieldError(id, null);
    }
    _fieldsWithError.clear();
  }

  /// Field errors go inline; anything else becomes a toast. [overrides]
  /// handles screen-specific cases (return `true` when handled).
  void showSubmitError(
    Object error, {
    required AppToaster toaster,
    bool Function(ApiException e)? overrides,
  }) {
    final e = ApiException.from(error);
    if (overrides?.call(e) ?? false) return;

    final inline = e.fieldErrors.entries.where(
      (entry) => serverFieldIds.contains(entry.key),
    );
    if (inline.isNotEmpty && formKey.currentState != null) {
      for (final entry in inline) {
        setServerError(entry.key, entry.value);
      }
      toaster.error(
        'Check the form',
        description: 'Fix the highlighted fields.',
      );
      return;
    }
    toaster.apiError(e);
  }
}

import 'package:acanthis/acanthis.dart';

import '../exceptions/app_exception.dart';

/// Validates [json] against an acanthis [schema], then builds the DTO with
/// [fromJson] (json_serializable/freezed) from the *parsed* output — so
/// schema transformations (trim, lowercase) and stripped unknown keys apply.
///
/// Throws [ValidationException] with `{field: message}` details on failure.
T validate<T>(
  AcanthisType<Map<String, dynamic>> schema,
  Map<String, dynamic> json,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final outcome = schema.tryParse(json);
  if (!outcome.isValid) {
    throw ValidationException(issuesToErrors(outcome.issues));
  }
  return fromJson(outcome.value);
}

/// Flattens issues to `{ "field.path": "first message" }`.
/// Root-level issues (empty path) are reported under `body`.
Map<String, String> issuesToErrors(List<AcanthisIssue> issues) {
  final errors = <String, String>{};
  for (final issue in issues) {
    final key = issue.path.isEmpty ? 'body' : issue.path.join('.');
    errors.putIfAbsent(key, issue.formatMessage);
  }
  return errors;
}

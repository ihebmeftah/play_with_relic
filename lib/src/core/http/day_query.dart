import '../../dtos/project/project_schemas.dart';
import '../exceptions/app_exception.dart';

/// `?key=YYYY-MM-DD` as UTC midnight; absent/empty = `null`, invalid = 422.
DateTime? dayQuery(Map<String, String> query, String key) {
  final raw = query[key];
  if (raw == null || raw.isEmpty) return null;
  return parseDay(raw) ??
      (throw ValidationException({key: 'Must be a date (YYYY-MM-DD)'}));
}

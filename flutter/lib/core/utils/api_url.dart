/// Absolute URL of [path] (`/api/v1/avatars/...`, as the API sends it) on
/// the API at [apiBaseUrl]; `null` when [path] is null or empty.
Uri? apiUrl(String apiBaseUrl, String? path) {
  if (path == null || path.isEmpty) return null;
  final base = apiBaseUrl.endsWith('/')
      ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
      : apiBaseUrl;
  return Uri.tryParse('$base$path');
}

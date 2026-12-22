/// Public path of the avatar route; files are served by
/// `GET /api/v1/avatars/:file`.
const avatarRoutePrefix = '/api/v1/avatars';

/// The URL path of avatar [file] (relative to the API base), or `null`.
String? avatarUrlOf(String? file) =>
    file == null ? null : '$avatarRoutePrefix/$file';

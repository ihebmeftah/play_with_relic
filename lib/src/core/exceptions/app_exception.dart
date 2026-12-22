/// Base class for errors that map to an HTTP status code.
///
/// Throw these from services/controllers; `errorHandler()` middleware
/// turns them into JSON error responses.
class AppException implements Exception {
  const AppException(this.statusCode, this.message, {this.details});

  final int statusCode;
  final String message;
  final Object? details;

  Map<String, Object?> toJson() => {
    'error': {'status': statusCode, 'message': message, 'details': ?details},
  };

  @override
  String toString() => 'AppException($statusCode): $message';
}

class BadRequestException extends AppException {
  const BadRequestException(String message, {super.details})
    : super(400, message);
}

class ValidationException extends AppException {
  const ValidationException(Map<String, String> errors)
    : super(422, 'Validation failed', details: errors);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([String message = 'Unauthorized'])
    : super(401, message);
}

/// The token's session was ended (signed out, signed out from another
/// device, password changed). Clients must sign in again.
class SessionEndedException extends UnauthorizedException {
  const SessionEndedException() : super('Session ended');
}

/// Authenticated, but not allowed to do this (e.g. not an admin).
class ForbiddenException extends AppException {
  const ForbiddenException([String message = 'Forbidden'])
    : super(403, message);
}

class NotFoundException extends AppException {
  const NotFoundException([String message = 'Resource not found'])
    : super(404, message);
}

class ConflictException extends AppException {
  const ConflictException(String message) : super(409, message);
}

/// 429: too many attempts. Clients should wait [retryAfter] (sent as the
/// `Retry-After` header and in `details.retryAfter`, in seconds).
class TooManyRequestsException extends AppException {
  TooManyRequestsException(
    this.retryAfter, [
    String message = 'Too many attempts, try again later',
  ]) : super(429, message, details: {'retryAfter': _seconds(retryAfter)});

  final Duration retryAfter;

  int get retryAfterSeconds => _seconds(retryAfter);

  static int _seconds(Duration d) =>
      d.inMilliseconds <= 0 ? 1 : (d.inMilliseconds / 1000).ceil();
}

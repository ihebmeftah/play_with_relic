import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../dtos/auth/session_response_dto.dart';
import '../entities/account_ref.dart';
import '../middleware/authenticate.dart';
import '../services/session_service.dart';
import 'profile_controller.dart';

/// HTTP layer for the caller's signed-in devices (admins and users).
class SessionController {
  SessionController(this._sessions);

  final SessionService _sessions;

  /// GET /api/v1/auth/sessions — current first, then most recent.
  Future<Response> list(Request req) async {
    final views = await _sessions.list(_me(req), currentSessionId(req));
    return JsonResponse.ok({
      'data': [
        for (final v in views)
          SessionResponseDto.fromEntity(
            v.session,
            current: v.current,
            online: v.online,
          ).toJson(),
      ],
    });
  }

  /// DELETE /api/v1/auth/sessions/:id — signs that device out.
  Future<Response> revoke(Request req) async {
    await _sessions.revoke(
      _me(req),
      currentSessionId(req),
      req.pathParameters.get(idParam),
    );
    return JsonResponse.noContent();
  }

  /// DELETE /api/v1/auth/sessions — signs out every other device.
  Future<Response> revokeOthers(Request req) async {
    final count = await _sessions.revokeOthers(_me(req), currentSessionId(req));
    return JsonResponse.ok({
      'data': {'revoked': count},
    });
  }

  static AccountRef _me(Request req) =>
      AccountRef(role: req.auth.role, id: req.auth.id);
}

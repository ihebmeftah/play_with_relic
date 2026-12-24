import 'package:relic/relic.dart';

import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/meeting/meeting_request_dtos.dart';
import '../dtos/meeting/meeting_response_dto.dart';
import '../middleware/authenticate.dart';
import '../services/meeting_service.dart';

/// HTTP layer for meetings (lists come from `GET /calendar`).
class MeetingController {
  MeetingController(this._service);

  final MeetingService _service;

  /// GET /api/v1/meetings/people — who can be invited.
  Future<Response> people(Request req) async => JsonResponse.ok({
    'data': [
      for (final a in await _service.people(req.account))
        PersonDto.fromAccount(a).toJson(),
    ],
  });

  /// GET /api/v1/meetings/:id
  Future<Response> show(Request req) async => JsonResponse.ok({
    'data': _json(
      await _service.getById(req.account, req.pathParameters.get(idParam)),
    ),
  });

  /// POST /api/v1/meetings
  Future<Response> store(Request req) async {
    final dto = CreateMeetingDto.validated(await req.readJsonObject());
    return JsonResponse.created({
      'data': _json(await _service.create(req.account, dto)),
    });
  }

  /// PUT/PATCH /api/v1/meetings/:id
  Future<Response> update(Request req) async {
    final id = req.pathParameters.get(idParam);
    final dto = UpdateMeetingDto.validated(await req.readJsonObject());
    return JsonResponse.ok({
      'data': _json(await _service.update(req.account, id, dto)),
    });
  }

  /// DELETE /api/v1/meetings/:id
  Future<Response> destroy(Request req) async {
    await _service.delete(req.account, req.pathParameters.get(idParam));
    return JsonResponse.noContent();
  }

  static Map<String, dynamic> _json(MeetingView v) =>
      MeetingResponseDto.fromView(v).toJson();
}

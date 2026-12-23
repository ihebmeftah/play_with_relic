import 'package:relic/relic.dart';

import '../core/exceptions/app_exception.dart';
import '../core/http/attachment_response.dart';
import '../core/http/json_response.dart';
import '../core/http/path_params.dart';
import '../core/http/request_extensions.dart';
import '../dtos/inbox/inbox_response_dtos.dart';
import '../dtos/inbox/send_message_dto.dart';
import '../entities/account_ref.dart';
import '../entities/role.dart';
import '../middleware/authenticate.dart';
import '../services/inbox_service.dart';

/// HTTP layer for the inbox. Any signed-in account (admin or user); the
/// realtime side is `RealtimeHub`.
class InboxController {
  InboxController(this._service);

  final InboxService _service;

  /// GET /api/v1/inbox/conversations
  Future<Response> conversations(Request req) async {
    final rows = await _service.conversations(_me(req));
    return JsonResponse.ok({
      'data': [
        for (final c in rows)
          ConversationResponseDto(
            contact: ContactDto.fromAccount(c.contact, online: c.online),
            lastMessage: c.lastMessage == null
                ? null
                : MessageResponseDto.fromEntity(c.lastMessage!),
            unreadCount: c.unread,
          ).toJson(),
      ],
    });
  }

  /// GET /api/v1/inbox/unread-count
  Future<Response> unreadCount(Request req) async => JsonResponse.ok({
    'data': {'count': await _service.unreadCount(_me(req))},
  });

  /// GET /api/v1/inbox/conversations/:role/:contactId/messages?beforeId=&limit=
  Future<Response> messages(Request req) async {
    final page = await _service.messages(
      _me(req),
      _contact(req),
      beforeId: req.queryParameters(beforeIdQueryParam),
      limit:
          req.queryParameters(limitQueryParam) ?? InboxService.defaultPageSize,
    );
    return JsonResponse.ok({
      'data': [
        for (final m in page.messages)
          MessageResponseDto.fromEntity(m).toJson(),
      ],
      'meta': {'hasMore': page.hasMore},
    });
  }

  /// POST /api/v1/inbox/conversations/:role/:contactId/messages
  Future<Response> send(Request req) async {
    final dto = SendMessageDto.validated(await req.readJsonObject());
    final message = await _service.send(
      _me(req),
      _contact(req),
      dto.body,
      attachmentIds: dto.attachmentIds,
    );
    return JsonResponse.created({
      'data': MessageResponseDto.fromEntity(message).toJson(),
    });
  }

  /// DELETE /api/v1/inbox/messages/:id — returns the "deleted" marker.
  Future<Response> destroy(Request req) async {
    final message = await _service.delete(
      _me(req),
      req.pathParameters.get(idParam),
    );
    return JsonResponse.ok({
      'data': MessageResponseDto.fromEntity(message).toJson(),
    });
  }

  /// GET /api/v1/inbox/messages/:id/attachments/:attachmentId — the file.
  Future<Response> attachment(Request req) async => attachmentResponse(
    await _service.attachment(
      _me(req),
      req.pathParameters.get(idParam),
      req.pathParameters.get(attachmentIdParam),
    ),
  );

  /// POST /api/v1/inbox/conversations/:role/:contactId/read
  Future<Response> read(Request req) async {
    final result = await _service.markRead(_me(req), _contact(req));
    return JsonResponse.ok({
      'data': {
        'messageIds': result.messageIds,
        'readAt': result.readAt.toUtc().toIso8601String(),
      },
    });
  }

  static AccountRef _me(Request req) =>
      AccountRef(role: req.auth.role, id: req.auth.id);

  /// `:role` (`admin` | `user`) + `:contactId`; another role is 404.
  static AccountRef _contact(Request req) {
    final raw = req.rawPathParameters[#role];
    final role = Role.values.where((r) => r.name == raw).firstOrNull;
    if (role == null) throw NotFoundException('Unknown role $raw');
    return AccountRef(role: role, id: req.pathParameters.get(contactIdParam));
  }
}

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'inbox_schemas.dart';

part 'send_message_dto.freezed.dart';
part 'send_message_dto.g.dart';

/// Input DTO for `POST /api/v1/inbox/conversations/:role/:contactId/messages`.
@freezed
abstract class SendMessageDto with _$SendMessageDto {
  const factory SendMessageDto({
    @Default('') String body,

    /// The sender's staged uploads.
    @Default(<int>[]) List<int> attachmentIds,
  }) = _SendMessageDto;

  /// Raw mapping only — no validation. Use [SendMessageDto.validated].
  factory SendMessageDto.fromJson(Map<String, dynamic> json) =>
      _$SendMessageDtoFromJson(json);

  /// Validates against [sendMessageSchema]; throws `ValidationException`.
  factory SendMessageDto.validated(Map<String, dynamic> json) =>
      validate(sendMessageSchema, json, SendMessageDto.fromJson);
}

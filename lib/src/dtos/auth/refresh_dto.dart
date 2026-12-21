import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/validation/validate.dart';
import 'auth_schemas.dart';

part 'refresh_dto.freezed.dart';
part 'refresh_dto.g.dart';

/// Input DTO for `POST /api/v1/auth/refresh` and `POST /api/v1/auth/logout`.
@freezed
abstract class RefreshDto with _$RefreshDto {
  const factory RefreshDto({required String refreshToken}) = _RefreshDto;

  /// Raw mapping only — no validation. Use [RefreshDto.validated] for input.
  factory RefreshDto.fromJson(Map<String, dynamic> json) =>
      _$RefreshDtoFromJson(json);

  /// Validates against [refreshSchema]; throws `ValidationException`.
  factory RefreshDto.validated(Map<String, dynamic> json) =>
      validate(refreshSchema, json, RefreshDto.fromJson);
}

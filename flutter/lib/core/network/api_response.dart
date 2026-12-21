import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

/// The API's success envelope: `{"data": <T>}`.
@JsonSerializable(genericArgumentFactories: true, createToJson: false)
class ApiResponse<T> {
  const ApiResponse({required this.data});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ApiResponseFromJson(json, fromJsonT);

  final T data;
}

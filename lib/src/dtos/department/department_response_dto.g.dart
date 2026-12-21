// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'department_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DepartmentResponseDto _$DepartmentResponseDtoFromJson(
  Map<String, dynamic> json,
) => _DepartmentResponseDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String?,
  userCount: (json['userCount'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$DepartmentResponseDtoToJson(
  _DepartmentResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'userCount': instance.userCount,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

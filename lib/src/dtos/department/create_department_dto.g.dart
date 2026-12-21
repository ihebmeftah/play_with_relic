// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_department_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateDepartmentDto _$CreateDepartmentDtoFromJson(Map<String, dynamic> json) =>
    _CreateDepartmentDto(
      name: json['name'] as String,
      description: json['description'] as String?,
    );

Map<String, dynamic> _$CreateDepartmentDtoToJson(
  _CreateDepartmentDto instance,
) => <String, dynamic>{
  'name': instance.name,
  'description': instance.description,
};

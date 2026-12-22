// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UpdateUserDto _$UpdateUserDtoFromJson(Map<String, dynamic> json) =>
    _UpdateUserDto(
      name: json['name'] as String?,
      email: json['email'] as String?,
      password: json['password'] as String?,
      departmentId: (json['departmentId'] as num?)?.toInt(),
      isActive: json['isActive'] as bool?,
      permissions: (json['permissions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$UpdateUserDtoToJson(_UpdateUserDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'password': instance.password,
      'departmentId': instance.departmentId,
      'isActive': instance.isActive,
      'permissions': instance.permissions,
    };

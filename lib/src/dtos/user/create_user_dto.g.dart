// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateUserDto _$CreateUserDtoFromJson(Map<String, dynamic> json) =>
    _CreateUserDto(
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      role: $enumDecodeNullable(_$RoleEnumMap, json['role']) ?? Role.user,
    );

Map<String, dynamic> _$CreateUserDtoToJson(_CreateUserDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'password': instance.password,
      'role': _$RoleEnumMap[instance.role]!,
    };

const _$RoleEnumMap = {Role.user: 'user', Role.admin: 'admin'};

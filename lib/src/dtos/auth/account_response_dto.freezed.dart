// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AccountResponseDto {

 int get id; String get name; String get email; Role get role;/// The owning admin; only present for users.
@JsonKey(includeIfNull: false) int? get adminId; DateTime get createdAt; DateTime? get updatedAt;/// Profile photo, relative to the API base (`/api/v1/avatars/...`).
 String? get avatarUrl;/// `Permission` keys (`projects.create`, …); every one for an admin.
 List<String> get permissions;
/// Create a copy of AccountResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountResponseDtoCopyWith<AccountResponseDto> get copyWith => _$AccountResponseDtoCopyWithImpl<AccountResponseDto>(this as AccountResponseDto, _$identity);

  /// Serializes this AccountResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccountResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.adminId, _this.adminId) || other.adminId == _this.adminId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccountResponseDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.email,_this.role,_this.adminId,_this.createdAt,_this.updatedAt,_this.avatarUrl,const DeepCollectionEquality().hash(_this.permissions));
}

@override
String toString() {
  final _this = this as AccountResponseDto;
  return 'AccountResponseDto(id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, role: ${_this.role}, adminId: ${_this.adminId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, avatarUrl: ${_this.avatarUrl}, permissions: ${_this.permissions})';
}


}

/// @nodoc
abstract mixin class $AccountResponseDtoCopyWith<$Res>  {
  factory $AccountResponseDtoCopyWith(AccountResponseDto value, $Res Function(AccountResponseDto) _then) = _$AccountResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String email, Role role,@JsonKey(includeIfNull: false) int? adminId, DateTime createdAt, DateTime? updatedAt, String? avatarUrl, List<String> permissions
});




}
/// @nodoc
class _$AccountResponseDtoCopyWithImpl<$Res>
    implements $AccountResponseDtoCopyWith<$Res> {
  _$AccountResponseDtoCopyWithImpl(this._self, this._then);

  final AccountResponseDto _self;
  final $Res Function(AccountResponseDto) _then;

/// Create a copy of AccountResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? email = null,Object? role = null,Object? adminId = freezed,Object? createdAt = null,Object? updatedAt = freezed,Object? avatarUrl = freezed,Object? permissions = null,}) {
  return _then(AccountResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,adminId: freezed == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,permissions: null == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountResponseDto].
extension AccountResponseDtoPatterns on AccountResponseDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountResponseDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AccountResponseDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AccountResponseDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String email,  Role role, @JsonKey(includeIfNull: false)  int? adminId,  DateTime createdAt,  DateTime? updatedAt,  String? avatarUrl,  List<String> permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountResponseDto() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.role,_that.adminId,_that.createdAt,_that.updatedAt,_that.avatarUrl,_that.permissions);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String email,  Role role, @JsonKey(includeIfNull: false)  int? adminId,  DateTime createdAt,  DateTime? updatedAt,  String? avatarUrl,  List<String> permissions)  $default,) {final _that = this;
switch (_that) {
case _AccountResponseDto():
return $default(_that.id,_that.name,_that.email,_that.role,_that.adminId,_that.createdAt,_that.updatedAt,_that.avatarUrl,_that.permissions);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String email,  Role role, @JsonKey(includeIfNull: false)  int? adminId,  DateTime createdAt,  DateTime? updatedAt,  String? avatarUrl,  List<String> permissions)?  $default,) {final _that = this;
switch (_that) {
case _AccountResponseDto() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.role,_that.adminId,_that.createdAt,_that.updatedAt,_that.avatarUrl,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccountResponseDto implements AccountResponseDto {
  const _AccountResponseDto({required this.id, required this.name, required this.email, required this.role, @JsonKey(includeIfNull: false) this.adminId, required this.createdAt, this.updatedAt, this.avatarUrl,  List<String> permissions = const <String>[]}): _permissions = permissions;
  factory _AccountResponseDto.fromJson(Map<String, dynamic> json) => _$AccountResponseDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  String email;
@override final  Role role;
/// The owning admin; only present for users.
@override@JsonKey(includeIfNull: false) final  int? adminId;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;
/// Profile photo, relative to the API base (`/api/v1/avatars/...`).
@override final  String? avatarUrl;
/// `Permission` keys (`projects.create`, …); every one for an admin.
 final  List<String> _permissions;
/// `Permission` keys (`projects.create`, …); every one for an admin.
@override@JsonKey() List<String> get permissions {
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_permissions);
}


/// Create a copy of AccountResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountResponseDtoCopyWith<_AccountResponseDto> get copyWith => __$AccountResponseDtoCopyWithImpl<_AccountResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccountResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.adminId, adminId) || other.adminId == adminId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&const DeepCollectionEquality().equals(other.permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,email,role,adminId,createdAt,updatedAt,avatarUrl,const DeepCollectionEquality().hash(_permissions));
}

@override
String toString() {
    return 'AccountResponseDto(id: $id, name: $name, email: $email, role: $role, adminId: $adminId, createdAt: $createdAt, updatedAt: $updatedAt, avatarUrl: $avatarUrl, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$AccountResponseDtoCopyWith<$Res> implements $AccountResponseDtoCopyWith<$Res> {
  factory _$AccountResponseDtoCopyWith(_AccountResponseDto value, $Res Function(_AccountResponseDto) _then) = __$AccountResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String email, Role role,@JsonKey(includeIfNull: false) int? adminId, DateTime createdAt, DateTime? updatedAt, String? avatarUrl, List<String> permissions
});




}
/// @nodoc
class __$AccountResponseDtoCopyWithImpl<$Res>
    implements _$AccountResponseDtoCopyWith<$Res> {
  __$AccountResponseDtoCopyWithImpl(this._self, this._then);

  final _AccountResponseDto _self;
  final $Res Function(_AccountResponseDto) _then;

/// Create a copy of AccountResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? email = null,Object? role = null,Object? adminId = freezed,Object? createdAt = null,Object? updatedAt = freezed,Object? avatarUrl = freezed,Object? permissions = null,}) {
  return _then(_AccountResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,adminId: freezed == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,permissions: null == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on

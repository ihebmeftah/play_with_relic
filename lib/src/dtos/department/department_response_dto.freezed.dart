// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'department_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DepartmentResponseDto {

 int get id; String get name; String? get description;/// How many of the admin's users are in this department.
 int get userCount; DateTime get createdAt; DateTime? get updatedAt;
/// Create a copy of DepartmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DepartmentResponseDtoCopyWith<DepartmentResponseDto> get copyWith => _$DepartmentResponseDtoCopyWithImpl<DepartmentResponseDto>(this as DepartmentResponseDto, _$identity);

  /// Serializes this DepartmentResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DepartmentResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DepartmentResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.userCount, _this.userCount) || other.userCount == _this.userCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DepartmentResponseDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.userCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as DepartmentResponseDto;
  return 'DepartmentResponseDto(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, userCount: ${_this.userCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DepartmentResponseDtoCopyWith<$Res>  {
  factory $DepartmentResponseDtoCopyWith(DepartmentResponseDto value, $Res Function(DepartmentResponseDto) _then) = _$DepartmentResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? description, int userCount, DateTime createdAt, DateTime? updatedAt
});




}
/// @nodoc
class _$DepartmentResponseDtoCopyWithImpl<$Res>
    implements $DepartmentResponseDtoCopyWith<$Res> {
  _$DepartmentResponseDtoCopyWithImpl(this._self, this._then);

  final DepartmentResponseDto _self;
  final $Res Function(DepartmentResponseDto) _then;

/// Create a copy of DepartmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? userCount = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(DepartmentResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,userCount: null == userCount ? _self.userCount : userCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DepartmentResponseDto].
extension DepartmentResponseDtoPatterns on DepartmentResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DepartmentResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DepartmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DepartmentResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _DepartmentResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DepartmentResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _DepartmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? description,  int userCount,  DateTime createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DepartmentResponseDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.userCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? description,  int userCount,  DateTime createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DepartmentResponseDto():
return $default(_that.id,_that.name,_that.description,_that.userCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? description,  int userCount,  DateTime createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DepartmentResponseDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.userCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DepartmentResponseDto implements DepartmentResponseDto {
  const _DepartmentResponseDto({required this.id, required this.name, this.description, required this.userCount, required this.createdAt, this.updatedAt});
  factory _DepartmentResponseDto.fromJson(Map<String, dynamic> json) => _$DepartmentResponseDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? description;
/// How many of the admin's users are in this department.
@override final  int userCount;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of DepartmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DepartmentResponseDtoCopyWith<_DepartmentResponseDto> get copyWith => __$DepartmentResponseDtoCopyWithImpl<_DepartmentResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DepartmentResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DepartmentResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.userCount, userCount) || other.userCount == userCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,userCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'DepartmentResponseDto(id: $id, name: $name, description: $description, userCount: $userCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DepartmentResponseDtoCopyWith<$Res> implements $DepartmentResponseDtoCopyWith<$Res> {
  factory _$DepartmentResponseDtoCopyWith(_DepartmentResponseDto value, $Res Function(_DepartmentResponseDto) _then) = __$DepartmentResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? description, int userCount, DateTime createdAt, DateTime? updatedAt
});




}
/// @nodoc
class __$DepartmentResponseDtoCopyWithImpl<$Res>
    implements _$DepartmentResponseDtoCopyWith<$Res> {
  __$DepartmentResponseDtoCopyWithImpl(this._self, this._then);

  final _DepartmentResponseDto _self;
  final $Res Function(_DepartmentResponseDto) _then;

/// Create a copy of DepartmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? userCount = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_DepartmentResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,userCount: null == userCount ? _self.userCount : userCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

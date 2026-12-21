// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_department_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateDepartmentDto {

 String? get name; String? get description;/// Whether `description` was in the body: `null` then means "clear it",
/// while an absent key means "unchanged".
@JsonKey(includeFromJson: false, includeToJson: false) bool get descriptionProvided;
/// Create a copy of UpdateDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateDepartmentDtoCopyWith<UpdateDepartmentDto> get copyWith => _$UpdateDepartmentDtoCopyWithImpl<UpdateDepartmentDto>(this as UpdateDepartmentDto, _$identity);

  /// Serializes this UpdateDepartmentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateDepartmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateDepartmentDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.descriptionProvided, _this.descriptionProvided) || other.descriptionProvided == _this.descriptionProvided));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateDepartmentDto;
  return Object.hash(runtimeType,_this.name,_this.description,_this.descriptionProvided);
}

@override
String toString() {
  final _this = this as UpdateDepartmentDto;
  return 'UpdateDepartmentDto(name: ${_this.name}, description: ${_this.description}, descriptionProvided: ${_this.descriptionProvided})';
}


}

/// @nodoc
abstract mixin class $UpdateDepartmentDtoCopyWith<$Res>  {
  factory $UpdateDepartmentDtoCopyWith(UpdateDepartmentDto value, $Res Function(UpdateDepartmentDto) _then) = _$UpdateDepartmentDtoCopyWithImpl;
@useResult
$Res call({
 String? name, String? description,@JsonKey(includeFromJson: false, includeToJson: false) bool descriptionProvided
});




}
/// @nodoc
class _$UpdateDepartmentDtoCopyWithImpl<$Res>
    implements $UpdateDepartmentDtoCopyWith<$Res> {
  _$UpdateDepartmentDtoCopyWithImpl(this._self, this._then);

  final UpdateDepartmentDto _self;
  final $Res Function(UpdateDepartmentDto) _then;

/// Create a copy of UpdateDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? description = freezed,Object? descriptionProvided = null,}) {
  return _then(UpdateDepartmentDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,descriptionProvided: null == descriptionProvided ? _self.descriptionProvided : descriptionProvided // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateDepartmentDto].
extension UpdateDepartmentDtoPatterns on UpdateDepartmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateDepartmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateDepartmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateDepartmentDto value)  $default,){
final _that = this;
switch (_that) {
case _UpdateDepartmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateDepartmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateDepartmentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? description, @JsonKey(includeFromJson: false, includeToJson: false)  bool descriptionProvided)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateDepartmentDto() when $default != null:
return $default(_that.name,_that.description,_that.descriptionProvided);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? description, @JsonKey(includeFromJson: false, includeToJson: false)  bool descriptionProvided)  $default,) {final _that = this;
switch (_that) {
case _UpdateDepartmentDto():
return $default(_that.name,_that.description,_that.descriptionProvided);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? description, @JsonKey(includeFromJson: false, includeToJson: false)  bool descriptionProvided)?  $default,) {final _that = this;
switch (_that) {
case _UpdateDepartmentDto() when $default != null:
return $default(_that.name,_that.description,_that.descriptionProvided);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateDepartmentDto implements UpdateDepartmentDto {
  const _UpdateDepartmentDto({this.name, this.description, @JsonKey(includeFromJson: false, includeToJson: false) this.descriptionProvided = false});
  factory _UpdateDepartmentDto.fromJson(Map<String, dynamic> json) => _$UpdateDepartmentDtoFromJson(json);

@override final  String? name;
@override final  String? description;
/// Whether `description` was in the body: `null` then means "clear it",
/// while an absent key means "unchanged".
@override@JsonKey(includeFromJson: false, includeToJson: false) final  bool descriptionProvided;

/// Create a copy of UpdateDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateDepartmentDtoCopyWith<_UpdateDepartmentDto> get copyWith => __$UpdateDepartmentDtoCopyWithImpl<_UpdateDepartmentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateDepartmentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateDepartmentDto&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.descriptionProvided, descriptionProvided) || other.descriptionProvided == descriptionProvided));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,description,descriptionProvided);
}

@override
String toString() {
    return 'UpdateDepartmentDto(name: $name, description: $description, descriptionProvided: $descriptionProvided)';
}


}

/// @nodoc
abstract mixin class _$UpdateDepartmentDtoCopyWith<$Res> implements $UpdateDepartmentDtoCopyWith<$Res> {
  factory _$UpdateDepartmentDtoCopyWith(_UpdateDepartmentDto value, $Res Function(_UpdateDepartmentDto) _then) = __$UpdateDepartmentDtoCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? description,@JsonKey(includeFromJson: false, includeToJson: false) bool descriptionProvided
});




}
/// @nodoc
class __$UpdateDepartmentDtoCopyWithImpl<$Res>
    implements _$UpdateDepartmentDtoCopyWith<$Res> {
  __$UpdateDepartmentDtoCopyWithImpl(this._self, this._then);

  final _UpdateDepartmentDto _self;
  final $Res Function(_UpdateDepartmentDto) _then;

/// Create a copy of UpdateDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? description = freezed,Object? descriptionProvided = null,}) {
  return _then(_UpdateDepartmentDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,descriptionProvided: null == descriptionProvided ? _self.descriptionProvided : descriptionProvided // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

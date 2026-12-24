// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meeting_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonDto {

 Role get role; int get id; String get name; String get email; String? get avatarUrl;
/// Create a copy of PersonDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<PersonDto> get copyWith => _$PersonDtoCopyWithImpl<PersonDto>(this as PersonDto, _$identity);

  /// Serializes this PersonDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonDto;
  return Object.hash(runtimeType,_this.role,_this.id,_this.name,_this.email,_this.avatarUrl);
}

@override
String toString() {
  final _this = this as PersonDto;
  return 'PersonDto(role: ${_this.role}, id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, avatarUrl: ${_this.avatarUrl})';
}


}

/// @nodoc
abstract mixin class $PersonDtoCopyWith<$Res>  {
  factory $PersonDtoCopyWith(PersonDto value, $Res Function(PersonDto) _then) = _$PersonDtoCopyWithImpl;
@useResult
$Res call({
 Role role, int id, String name, String email, String? avatarUrl
});




}
/// @nodoc
class _$PersonDtoCopyWithImpl<$Res>
    implements $PersonDtoCopyWith<$Res> {
  _$PersonDtoCopyWithImpl(this._self, this._then);

  final PersonDto _self;
  final $Res Function(PersonDto) _then;

/// Create a copy of PersonDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? id = null,Object? name = null,Object? email = null,Object? avatarUrl = freezed,}) {
  return _then(PersonDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonDto].
extension PersonDtoPatterns on PersonDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonDto value)  $default,){
final _that = this;
switch (_that) {
case _PersonDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonDto value)?  $default,){
final _that = this;
switch (_that) {
case _PersonDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Role role,  int id,  String name,  String email,  String? avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonDto() when $default != null:
return $default(_that.role,_that.id,_that.name,_that.email,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Role role,  int id,  String name,  String email,  String? avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _PersonDto():
return $default(_that.role,_that.id,_that.name,_that.email,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Role role,  int id,  String name,  String email,  String? avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _PersonDto() when $default != null:
return $default(_that.role,_that.id,_that.name,_that.email,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PersonDto implements PersonDto {
  const _PersonDto({required this.role, required this.id, required this.name, required this.email, this.avatarUrl});
  factory _PersonDto.fromJson(Map<String, dynamic> json) => _$PersonDtoFromJson(json);

@override final  Role role;
@override final  int id;
@override final  String name;
@override final  String email;
@override final  String? avatarUrl;

/// Create a copy of PersonDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonDtoCopyWith<_PersonDto> get copyWith => __$PersonDtoCopyWithImpl<_PersonDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonDto&&(identical(other.role, role) || other.role == role)&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,id,name,email,avatarUrl);
}

@override
String toString() {
    return 'PersonDto(role: $role, id: $id, name: $name, email: $email, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$PersonDtoCopyWith<$Res> implements $PersonDtoCopyWith<$Res> {
  factory _$PersonDtoCopyWith(_PersonDto value, $Res Function(_PersonDto) _then) = __$PersonDtoCopyWithImpl;
@override @useResult
$Res call({
 Role role, int id, String name, String email, String? avatarUrl
});




}
/// @nodoc
class __$PersonDtoCopyWithImpl<$Res>
    implements _$PersonDtoCopyWith<$Res> {
  __$PersonDtoCopyWithImpl(this._self, this._then);

  final _PersonDto _self;
  final $Res Function(_PersonDto) _then;

/// Create a copy of PersonDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? id = null,Object? name = null,Object? email = null,Object? avatarUrl = freezed,}) {
  return _then(_PersonDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$MeetingAttendeeDto {

 PersonDto get person; bool get required;
/// Create a copy of MeetingAttendeeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingAttendeeDtoCopyWith<MeetingAttendeeDto> get copyWith => _$MeetingAttendeeDtoCopyWithImpl<MeetingAttendeeDto>(this as MeetingAttendeeDto, _$identity);

  /// Serializes this MeetingAttendeeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MeetingAttendeeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeetingAttendeeDto&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.required, _this.required) || other.required == _this.required));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MeetingAttendeeDto;
  return Object.hash(runtimeType,_this.person,_this.required);
}

@override
String toString() {
  final _this = this as MeetingAttendeeDto;
  return 'MeetingAttendeeDto(person: ${_this.person}, required: ${_this.required})';
}


}

/// @nodoc
abstract mixin class $MeetingAttendeeDtoCopyWith<$Res>  {
  factory $MeetingAttendeeDtoCopyWith(MeetingAttendeeDto value, $Res Function(MeetingAttendeeDto) _then) = _$MeetingAttendeeDtoCopyWithImpl;
@useResult
$Res call({
 PersonDto person, bool required
});


$PersonDtoCopyWith<$Res> get person;

}
/// @nodoc
class _$MeetingAttendeeDtoCopyWithImpl<$Res>
    implements $MeetingAttendeeDtoCopyWith<$Res> {
  _$MeetingAttendeeDtoCopyWithImpl(this._self, this._then);

  final MeetingAttendeeDto _self;
  final $Res Function(MeetingAttendeeDto) _then;

/// Create a copy of MeetingAttendeeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? person = null,Object? required = null,}) {
  return _then(MeetingAttendeeDto(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonDto,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of MeetingAttendeeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<$Res> get person {
  
  return $PersonDtoCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// Adds pattern-matching-related methods to [MeetingAttendeeDto].
extension MeetingAttendeeDtoPatterns on MeetingAttendeeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeetingAttendeeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeetingAttendeeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeetingAttendeeDto value)  $default,){
final _that = this;
switch (_that) {
case _MeetingAttendeeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeetingAttendeeDto value)?  $default,){
final _that = this;
switch (_that) {
case _MeetingAttendeeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PersonDto person,  bool required)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeetingAttendeeDto() when $default != null:
return $default(_that.person,_that.required);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PersonDto person,  bool required)  $default,) {final _that = this;
switch (_that) {
case _MeetingAttendeeDto():
return $default(_that.person,_that.required);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PersonDto person,  bool required)?  $default,) {final _that = this;
switch (_that) {
case _MeetingAttendeeDto() when $default != null:
return $default(_that.person,_that.required);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MeetingAttendeeDto implements MeetingAttendeeDto {
  const _MeetingAttendeeDto({required this.person, required this.required});
  factory _MeetingAttendeeDto.fromJson(Map<String, dynamic> json) => _$MeetingAttendeeDtoFromJson(json);

@override final  PersonDto person;
@override final  bool required;

/// Create a copy of MeetingAttendeeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeetingAttendeeDtoCopyWith<_MeetingAttendeeDto> get copyWith => __$MeetingAttendeeDtoCopyWithImpl<_MeetingAttendeeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeetingAttendeeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeetingAttendeeDto&&(identical(other.person, person) || other.person == person)&&(identical(other.required, required) || other.required == required));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,person,required);
}

@override
String toString() {
    return 'MeetingAttendeeDto(person: $person, required: $required)';
}


}

/// @nodoc
abstract mixin class _$MeetingAttendeeDtoCopyWith<$Res> implements $MeetingAttendeeDtoCopyWith<$Res> {
  factory _$MeetingAttendeeDtoCopyWith(_MeetingAttendeeDto value, $Res Function(_MeetingAttendeeDto) _then) = __$MeetingAttendeeDtoCopyWithImpl;
@override @useResult
$Res call({
 PersonDto person, bool required
});


@override $PersonDtoCopyWith<$Res> get person;

}
/// @nodoc
class __$MeetingAttendeeDtoCopyWithImpl<$Res>
    implements _$MeetingAttendeeDtoCopyWith<$Res> {
  __$MeetingAttendeeDtoCopyWithImpl(this._self, this._then);

  final _MeetingAttendeeDto _self;
  final $Res Function(_MeetingAttendeeDto) _then;

/// Create a copy of MeetingAttendeeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? person = null,Object? required = null,}) {
  return _then(_MeetingAttendeeDto(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonDto,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MeetingAttendeeDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<$Res> get person {
  
  return $PersonDtoCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// @nodoc
mixin _$MeetingProjectDto {

 int get id; String get name;
/// Create a copy of MeetingProjectDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingProjectDtoCopyWith<MeetingProjectDto> get copyWith => _$MeetingProjectDtoCopyWithImpl<MeetingProjectDto>(this as MeetingProjectDto, _$identity);

  /// Serializes this MeetingProjectDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MeetingProjectDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeetingProjectDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MeetingProjectDto;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as MeetingProjectDto;
  return 'MeetingProjectDto(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $MeetingProjectDtoCopyWith<$Res>  {
  factory $MeetingProjectDtoCopyWith(MeetingProjectDto value, $Res Function(MeetingProjectDto) _then) = _$MeetingProjectDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class _$MeetingProjectDtoCopyWithImpl<$Res>
    implements $MeetingProjectDtoCopyWith<$Res> {
  _$MeetingProjectDtoCopyWithImpl(this._self, this._then);

  final MeetingProjectDto _self;
  final $Res Function(MeetingProjectDto) _then;

/// Create a copy of MeetingProjectDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(MeetingProjectDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MeetingProjectDto].
extension MeetingProjectDtoPatterns on MeetingProjectDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeetingProjectDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeetingProjectDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeetingProjectDto value)  $default,){
final _that = this;
switch (_that) {
case _MeetingProjectDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeetingProjectDto value)?  $default,){
final _that = this;
switch (_that) {
case _MeetingProjectDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeetingProjectDto() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name)  $default,) {final _that = this;
switch (_that) {
case _MeetingProjectDto():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name)?  $default,) {final _that = this;
switch (_that) {
case _MeetingProjectDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MeetingProjectDto implements MeetingProjectDto {
  const _MeetingProjectDto({required this.id, required this.name});
  factory _MeetingProjectDto.fromJson(Map<String, dynamic> json) => _$MeetingProjectDtoFromJson(json);

@override final  int id;
@override final  String name;

/// Create a copy of MeetingProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeetingProjectDtoCopyWith<_MeetingProjectDto> get copyWith => __$MeetingProjectDtoCopyWithImpl<_MeetingProjectDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeetingProjectDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeetingProjectDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'MeetingProjectDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$MeetingProjectDtoCopyWith<$Res> implements $MeetingProjectDtoCopyWith<$Res> {
  factory _$MeetingProjectDtoCopyWith(_MeetingProjectDto value, $Res Function(_MeetingProjectDto) _then) = __$MeetingProjectDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class __$MeetingProjectDtoCopyWithImpl<$Res>
    implements _$MeetingProjectDtoCopyWith<$Res> {
  __$MeetingProjectDtoCopyWithImpl(this._self, this._then);

  final _MeetingProjectDto _self;
  final $Res Function(_MeetingProjectDto) _then;

/// Create a copy of MeetingProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_MeetingProjectDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$MeetingResponseDto {

 int get id; String get title; String? get description; String? get location; DateTime get startsAt; DateTime get endsAt; MeetingProjectDto? get project; PersonDto? get organizer; List<MeetingAttendeeDto> get attendees; bool get canEdit; DateTime get createdAt; DateTime? get updatedAt;
/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingResponseDtoCopyWith<MeetingResponseDto> get copyWith => _$MeetingResponseDtoCopyWithImpl<MeetingResponseDto>(this as MeetingResponseDto, _$identity);

  /// Serializes this MeetingResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MeetingResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeetingResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.project, _this.project) || other.project == _this.project)&&(identical(other.organizer, _this.organizer) || other.organizer == _this.organizer)&&const DeepCollectionEquality().equals(other.attendees, _this.attendees)&&(identical(other.canEdit, _this.canEdit) || other.canEdit == _this.canEdit)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MeetingResponseDto;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.location,_this.startsAt,_this.endsAt,_this.project,_this.organizer,const DeepCollectionEquality().hash(_this.attendees),_this.canEdit,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as MeetingResponseDto;
  return 'MeetingResponseDto(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, location: ${_this.location}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, project: ${_this.project}, organizer: ${_this.organizer}, attendees: ${_this.attendees}, canEdit: ${_this.canEdit}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $MeetingResponseDtoCopyWith<$Res>  {
  factory $MeetingResponseDtoCopyWith(MeetingResponseDto value, $Res Function(MeetingResponseDto) _then) = _$MeetingResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, String title, String? description, String? location, DateTime startsAt, DateTime endsAt, MeetingProjectDto? project, PersonDto? organizer, List<MeetingAttendeeDto> attendees, bool canEdit, DateTime createdAt, DateTime? updatedAt
});


$MeetingProjectDtoCopyWith<$Res>? get project;$PersonDtoCopyWith<$Res>? get organizer;

}
/// @nodoc
class _$MeetingResponseDtoCopyWithImpl<$Res>
    implements $MeetingResponseDtoCopyWith<$Res> {
  _$MeetingResponseDtoCopyWithImpl(this._self, this._then);

  final MeetingResponseDto _self;
  final $Res Function(MeetingResponseDto) _then;

/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? location = freezed,Object? startsAt = null,Object? endsAt = null,Object? project = freezed,Object? organizer = freezed,Object? attendees = null,Object? canEdit = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(MeetingResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as MeetingProjectDto?,organizer: freezed == organizer ? _self.organizer : organizer // ignore: cast_nullable_to_non_nullable
as PersonDto?,attendees: null == attendees ? _self.attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<MeetingAttendeeDto>,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeetingProjectDtoCopyWith<$Res>? get project {
    if (_self.project == null) {
    return null;
  }

  return $MeetingProjectDtoCopyWith<$Res>(_self.project!, (value) {
    return _then(_self.copyWith(project: value));
  });
}/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<$Res>? get organizer {
    if (_self.organizer == null) {
    return null;
  }

  return $PersonDtoCopyWith<$Res>(_self.organizer!, (value) {
    return _then(_self.copyWith(organizer: value));
  });
}
}


/// Adds pattern-matching-related methods to [MeetingResponseDto].
extension MeetingResponseDtoPatterns on MeetingResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeetingResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeetingResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeetingResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _MeetingResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeetingResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _MeetingResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String? description,  String? location,  DateTime startsAt,  DateTime endsAt,  MeetingProjectDto? project,  PersonDto? organizer,  List<MeetingAttendeeDto> attendees,  bool canEdit,  DateTime createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeetingResponseDto() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.project,_that.organizer,_that.attendees,_that.canEdit,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String? description,  String? location,  DateTime startsAt,  DateTime endsAt,  MeetingProjectDto? project,  PersonDto? organizer,  List<MeetingAttendeeDto> attendees,  bool canEdit,  DateTime createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _MeetingResponseDto():
return $default(_that.id,_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.project,_that.organizer,_that.attendees,_that.canEdit,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String? description,  String? location,  DateTime startsAt,  DateTime endsAt,  MeetingProjectDto? project,  PersonDto? organizer,  List<MeetingAttendeeDto> attendees,  bool canEdit,  DateTime createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _MeetingResponseDto() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.project,_that.organizer,_that.attendees,_that.canEdit,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MeetingResponseDto implements MeetingResponseDto {
  const _MeetingResponseDto({required this.id, required this.title, this.description, this.location, required this.startsAt, required this.endsAt, this.project, this.organizer, required  List<MeetingAttendeeDto> attendees, required this.canEdit, required this.createdAt, this.updatedAt}): _attendees = attendees;
  factory _MeetingResponseDto.fromJson(Map<String, dynamic> json) => _$MeetingResponseDtoFromJson(json);

@override final  int id;
@override final  String title;
@override final  String? description;
@override final  String? location;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  MeetingProjectDto? project;
@override final  PersonDto? organizer;
 final  List<MeetingAttendeeDto> _attendees;
@override List<MeetingAttendeeDto> get attendees {
  if (_attendees is EqualUnmodifiableListView) return _attendees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendees);
}

@override final  bool canEdit;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeetingResponseDtoCopyWith<_MeetingResponseDto> get copyWith => __$MeetingResponseDtoCopyWithImpl<_MeetingResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MeetingResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeetingResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.project, project) || other.project == project)&&(identical(other.organizer, organizer) || other.organizer == organizer)&&const DeepCollectionEquality().equals(other.attendees, _attendees)&&(identical(other.canEdit, canEdit) || other.canEdit == canEdit)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,location,startsAt,endsAt,project,organizer,const DeepCollectionEquality().hash(_attendees),canEdit,createdAt,updatedAt);
}

@override
String toString() {
    return 'MeetingResponseDto(id: $id, title: $title, description: $description, location: $location, startsAt: $startsAt, endsAt: $endsAt, project: $project, organizer: $organizer, attendees: $attendees, canEdit: $canEdit, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$MeetingResponseDtoCopyWith<$Res> implements $MeetingResponseDtoCopyWith<$Res> {
  factory _$MeetingResponseDtoCopyWith(_MeetingResponseDto value, $Res Function(_MeetingResponseDto) _then) = __$MeetingResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String? description, String? location, DateTime startsAt, DateTime endsAt, MeetingProjectDto? project, PersonDto? organizer, List<MeetingAttendeeDto> attendees, bool canEdit, DateTime createdAt, DateTime? updatedAt
});


@override $MeetingProjectDtoCopyWith<$Res>? get project;@override $PersonDtoCopyWith<$Res>? get organizer;

}
/// @nodoc
class __$MeetingResponseDtoCopyWithImpl<$Res>
    implements _$MeetingResponseDtoCopyWith<$Res> {
  __$MeetingResponseDtoCopyWithImpl(this._self, this._then);

  final _MeetingResponseDto _self;
  final $Res Function(_MeetingResponseDto) _then;

/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? location = freezed,Object? startsAt = null,Object? endsAt = null,Object? project = freezed,Object? organizer = freezed,Object? attendees = null,Object? canEdit = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_MeetingResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as MeetingProjectDto?,organizer: freezed == organizer ? _self.organizer : organizer // ignore: cast_nullable_to_non_nullable
as PersonDto?,attendees: null == attendees ? _self._attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<MeetingAttendeeDto>,canEdit: null == canEdit ? _self.canEdit : canEdit // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeetingProjectDtoCopyWith<$Res>? get project {
    if (_self.project == null) {
    return null;
  }

  return $MeetingProjectDtoCopyWith<$Res>(_self.project!, (value) {
    return _then(_self.copyWith(project: value));
  });
}/// Create a copy of MeetingResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<$Res>? get organizer {
    if (_self.organizer == null) {
    return null;
  }

  return $PersonDtoCopyWith<$Res>(_self.organizer!, (value) {
    return _then(_self.copyWith(organizer: value));
  });
}
}

// dart format on

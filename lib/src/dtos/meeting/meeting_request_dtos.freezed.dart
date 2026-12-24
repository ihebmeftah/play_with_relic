// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meeting_request_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttendeeDto {

 Role get role; int get id; bool get required;
/// Create a copy of AttendeeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttendeeDtoCopyWith<AttendeeDto> get copyWith => _$AttendeeDtoCopyWithImpl<AttendeeDto>(this as AttendeeDto, _$identity);

  /// Serializes this AttendeeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AttendeeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttendeeDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.required, _this.required) || other.required == _this.required));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AttendeeDto;
  return Object.hash(runtimeType,_this.role,_this.id,_this.required);
}

@override
String toString() {
  final _this = this as AttendeeDto;
  return 'AttendeeDto(role: ${_this.role}, id: ${_this.id}, required: ${_this.required})';
}


}

/// @nodoc
abstract mixin class $AttendeeDtoCopyWith<$Res>  {
  factory $AttendeeDtoCopyWith(AttendeeDto value, $Res Function(AttendeeDto) _then) = _$AttendeeDtoCopyWithImpl;
@useResult
$Res call({
 Role role, int id, bool required
});




}
/// @nodoc
class _$AttendeeDtoCopyWithImpl<$Res>
    implements $AttendeeDtoCopyWith<$Res> {
  _$AttendeeDtoCopyWithImpl(this._self, this._then);

  final AttendeeDto _self;
  final $Res Function(AttendeeDto) _then;

/// Create a copy of AttendeeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? id = null,Object? required = null,}) {
  return _then(AttendeeDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AttendeeDto].
extension AttendeeDtoPatterns on AttendeeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttendeeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttendeeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttendeeDto value)  $default,){
final _that = this;
switch (_that) {
case _AttendeeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttendeeDto value)?  $default,){
final _that = this;
switch (_that) {
case _AttendeeDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Role role,  int id,  bool required)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttendeeDto() when $default != null:
return $default(_that.role,_that.id,_that.required);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Role role,  int id,  bool required)  $default,) {final _that = this;
switch (_that) {
case _AttendeeDto():
return $default(_that.role,_that.id,_that.required);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Role role,  int id,  bool required)?  $default,) {final _that = this;
switch (_that) {
case _AttendeeDto() when $default != null:
return $default(_that.role,_that.id,_that.required);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttendeeDto implements AttendeeDto {
  const _AttendeeDto({required this.role, required this.id, this.required = true});
  factory _AttendeeDto.fromJson(Map<String, dynamic> json) => _$AttendeeDtoFromJson(json);

@override final  Role role;
@override final  int id;
@override@JsonKey() final  bool required;

/// Create a copy of AttendeeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttendeeDtoCopyWith<_AttendeeDto> get copyWith => __$AttendeeDtoCopyWithImpl<_AttendeeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttendeeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttendeeDto&&(identical(other.role, role) || other.role == role)&&(identical(other.id, id) || other.id == id)&&(identical(other.required, required) || other.required == required));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,id,required);
}

@override
String toString() {
    return 'AttendeeDto(role: $role, id: $id, required: $required)';
}


}

/// @nodoc
abstract mixin class _$AttendeeDtoCopyWith<$Res> implements $AttendeeDtoCopyWith<$Res> {
  factory _$AttendeeDtoCopyWith(_AttendeeDto value, $Res Function(_AttendeeDto) _then) = __$AttendeeDtoCopyWithImpl;
@override @useResult
$Res call({
 Role role, int id, bool required
});




}
/// @nodoc
class __$AttendeeDtoCopyWithImpl<$Res>
    implements _$AttendeeDtoCopyWith<$Res> {
  __$AttendeeDtoCopyWithImpl(this._self, this._then);

  final _AttendeeDto _self;
  final $Res Function(_AttendeeDto) _then;

/// Create a copy of AttendeeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? id = null,Object? required = null,}) {
  return _then(_AttendeeDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$CreateMeetingDto {

 String get title; String? get description; String? get location; String get startsAt; String get endsAt; int? get projectId; List<AttendeeDto> get attendees;
/// Create a copy of CreateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateMeetingDtoCopyWith<CreateMeetingDto> get copyWith => _$CreateMeetingDtoCopyWithImpl<CreateMeetingDto>(this as CreateMeetingDto, _$identity);

  /// Serializes this CreateMeetingDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateMeetingDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateMeetingDto&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&const DeepCollectionEquality().equals(other.attendees, _this.attendees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateMeetingDto;
  return Object.hash(runtimeType,_this.title,_this.description,_this.location,_this.startsAt,_this.endsAt,_this.projectId,const DeepCollectionEquality().hash(_this.attendees));
}

@override
String toString() {
  final _this = this as CreateMeetingDto;
  return 'CreateMeetingDto(title: ${_this.title}, description: ${_this.description}, location: ${_this.location}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, projectId: ${_this.projectId}, attendees: ${_this.attendees})';
}


}

/// @nodoc
abstract mixin class $CreateMeetingDtoCopyWith<$Res>  {
  factory $CreateMeetingDtoCopyWith(CreateMeetingDto value, $Res Function(CreateMeetingDto) _then) = _$CreateMeetingDtoCopyWithImpl;
@useResult
$Res call({
 String title, String? description, String? location, String startsAt, String endsAt, int? projectId, List<AttendeeDto> attendees
});




}
/// @nodoc
class _$CreateMeetingDtoCopyWithImpl<$Res>
    implements $CreateMeetingDtoCopyWith<$Res> {
  _$CreateMeetingDtoCopyWithImpl(this._self, this._then);

  final CreateMeetingDto _self;
  final $Res Function(CreateMeetingDto) _then;

/// Create a copy of CreateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? description = freezed,Object? location = freezed,Object? startsAt = null,Object? endsAt = null,Object? projectId = freezed,Object? attendees = null,}) {
  return _then(CreateMeetingDto(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as String,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,attendees: null == attendees ? _self.attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<AttendeeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateMeetingDto].
extension CreateMeetingDtoPatterns on CreateMeetingDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateMeetingDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateMeetingDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateMeetingDto value)  $default,){
final _that = this;
switch (_that) {
case _CreateMeetingDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateMeetingDto value)?  $default,){
final _that = this;
switch (_that) {
case _CreateMeetingDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? description,  String? location,  String startsAt,  String endsAt,  int? projectId,  List<AttendeeDto> attendees)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateMeetingDto() when $default != null:
return $default(_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.attendees);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? description,  String? location,  String startsAt,  String endsAt,  int? projectId,  List<AttendeeDto> attendees)  $default,) {final _that = this;
switch (_that) {
case _CreateMeetingDto():
return $default(_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.attendees);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? description,  String? location,  String startsAt,  String endsAt,  int? projectId,  List<AttendeeDto> attendees)?  $default,) {final _that = this;
switch (_that) {
case _CreateMeetingDto() when $default != null:
return $default(_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.attendees);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateMeetingDto implements CreateMeetingDto {
  const _CreateMeetingDto({required this.title, this.description, this.location, required this.startsAt, required this.endsAt, this.projectId,  List<AttendeeDto> attendees = const <AttendeeDto>[]}): _attendees = attendees;
  factory _CreateMeetingDto.fromJson(Map<String, dynamic> json) => _$CreateMeetingDtoFromJson(json);

@override final  String title;
@override final  String? description;
@override final  String? location;
@override final  String startsAt;
@override final  String endsAt;
@override final  int? projectId;
 final  List<AttendeeDto> _attendees;
@override@JsonKey() List<AttendeeDto> get attendees {
  if (_attendees is EqualUnmodifiableListView) return _attendees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendees);
}


/// Create a copy of CreateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateMeetingDtoCopyWith<_CreateMeetingDto> get copyWith => __$CreateMeetingDtoCopyWithImpl<_CreateMeetingDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateMeetingDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateMeetingDto&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&const DeepCollectionEquality().equals(other.attendees, _attendees));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,description,location,startsAt,endsAt,projectId,const DeepCollectionEquality().hash(_attendees));
}

@override
String toString() {
    return 'CreateMeetingDto(title: $title, description: $description, location: $location, startsAt: $startsAt, endsAt: $endsAt, projectId: $projectId, attendees: $attendees)';
}


}

/// @nodoc
abstract mixin class _$CreateMeetingDtoCopyWith<$Res> implements $CreateMeetingDtoCopyWith<$Res> {
  factory _$CreateMeetingDtoCopyWith(_CreateMeetingDto value, $Res Function(_CreateMeetingDto) _then) = __$CreateMeetingDtoCopyWithImpl;
@override @useResult
$Res call({
 String title, String? description, String? location, String startsAt, String endsAt, int? projectId, List<AttendeeDto> attendees
});




}
/// @nodoc
class __$CreateMeetingDtoCopyWithImpl<$Res>
    implements _$CreateMeetingDtoCopyWith<$Res> {
  __$CreateMeetingDtoCopyWithImpl(this._self, this._then);

  final _CreateMeetingDto _self;
  final $Res Function(_CreateMeetingDto) _then;

/// Create a copy of CreateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = freezed,Object? location = freezed,Object? startsAt = null,Object? endsAt = null,Object? projectId = freezed,Object? attendees = null,}) {
  return _then(_CreateMeetingDto(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as String,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,attendees: null == attendees ? _self._attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<AttendeeDto>,
  ));
}


}


/// @nodoc
mixin _$UpdateMeetingDto {

 String? get title; String? get description; String? get location; String? get startsAt; String? get endsAt; int? get projectId;/// The whole new list; absent = unchanged.
 List<AttendeeDto>? get attendees;/// Keys present in the body: present + `null` clears a nullable field.
@JsonKey(includeFromJson: false, includeToJson: false) Set<String> get sentKeys;
/// Create a copy of UpdateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateMeetingDtoCopyWith<UpdateMeetingDto> get copyWith => _$UpdateMeetingDtoCopyWithImpl<UpdateMeetingDto>(this as UpdateMeetingDto, _$identity);

  /// Serializes this UpdateMeetingDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateMeetingDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateMeetingDto&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&const DeepCollectionEquality().equals(other.attendees, _this.attendees)&&const DeepCollectionEquality().equals(other.sentKeys, _this.sentKeys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateMeetingDto;
  return Object.hash(runtimeType,_this.title,_this.description,_this.location,_this.startsAt,_this.endsAt,_this.projectId,const DeepCollectionEquality().hash(_this.attendees),const DeepCollectionEquality().hash(_this.sentKeys));
}

@override
String toString() {
  final _this = this as UpdateMeetingDto;
  return 'UpdateMeetingDto(title: ${_this.title}, description: ${_this.description}, location: ${_this.location}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, projectId: ${_this.projectId}, attendees: ${_this.attendees}, sentKeys: ${_this.sentKeys})';
}


}

/// @nodoc
abstract mixin class $UpdateMeetingDtoCopyWith<$Res>  {
  factory $UpdateMeetingDtoCopyWith(UpdateMeetingDto value, $Res Function(UpdateMeetingDto) _then) = _$UpdateMeetingDtoCopyWithImpl;
@useResult
$Res call({
 String? title, String? description, String? location, String? startsAt, String? endsAt, int? projectId, List<AttendeeDto>? attendees,@JsonKey(includeFromJson: false, includeToJson: false) Set<String> sentKeys
});




}
/// @nodoc
class _$UpdateMeetingDtoCopyWithImpl<$Res>
    implements $UpdateMeetingDtoCopyWith<$Res> {
  _$UpdateMeetingDtoCopyWithImpl(this._self, this._then);

  final UpdateMeetingDto _self;
  final $Res Function(UpdateMeetingDto) _then;

/// Create a copy of UpdateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? description = freezed,Object? location = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? projectId = freezed,Object? attendees = freezed,Object? sentKeys = null,}) {
  return _then(UpdateMeetingDto(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as String?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,attendees: freezed == attendees ? _self.attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<AttendeeDto>?,sentKeys: null == sentKeys ? _self.sentKeys : sentKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateMeetingDto].
extension UpdateMeetingDtoPatterns on UpdateMeetingDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateMeetingDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateMeetingDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateMeetingDto value)  $default,){
final _that = this;
switch (_that) {
case _UpdateMeetingDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateMeetingDto value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateMeetingDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? description,  String? location,  String? startsAt,  String? endsAt,  int? projectId,  List<AttendeeDto>? attendees, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateMeetingDto() when $default != null:
return $default(_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.attendees,_that.sentKeys);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? description,  String? location,  String? startsAt,  String? endsAt,  int? projectId,  List<AttendeeDto>? attendees, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)  $default,) {final _that = this;
switch (_that) {
case _UpdateMeetingDto():
return $default(_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.attendees,_that.sentKeys);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? description,  String? location,  String? startsAt,  String? endsAt,  int? projectId,  List<AttendeeDto>? attendees, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)?  $default,) {final _that = this;
switch (_that) {
case _UpdateMeetingDto() when $default != null:
return $default(_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.attendees,_that.sentKeys);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateMeetingDto extends UpdateMeetingDto {
  const _UpdateMeetingDto({this.title, this.description, this.location, this.startsAt, this.endsAt, this.projectId,  List<AttendeeDto>? attendees, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys = const <String>{}}): _attendees = attendees,_sentKeys = sentKeys,super._();
  factory _UpdateMeetingDto.fromJson(Map<String, dynamic> json) => _$UpdateMeetingDtoFromJson(json);

@override final  String? title;
@override final  String? description;
@override final  String? location;
@override final  String? startsAt;
@override final  String? endsAt;
@override final  int? projectId;
/// The whole new list; absent = unchanged.
 final  List<AttendeeDto>? _attendees;
/// The whole new list; absent = unchanged.
@override List<AttendeeDto>? get attendees {
  final value = _attendees;
  if (value == null) return null;
  if (_attendees is EqualUnmodifiableListView) return _attendees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Keys present in the body: present + `null` clears a nullable field.
 final  Set<String> _sentKeys;
/// Keys present in the body: present + `null` clears a nullable field.
@override@JsonKey(includeFromJson: false, includeToJson: false) Set<String> get sentKeys {
  if (_sentKeys is EqualUnmodifiableSetView) return _sentKeys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_sentKeys);
}


/// Create a copy of UpdateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateMeetingDtoCopyWith<_UpdateMeetingDto> get copyWith => __$UpdateMeetingDtoCopyWithImpl<_UpdateMeetingDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateMeetingDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateMeetingDto&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&const DeepCollectionEquality().equals(other.attendees, _attendees)&&const DeepCollectionEquality().equals(other.sentKeys, _sentKeys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,description,location,startsAt,endsAt,projectId,const DeepCollectionEquality().hash(_attendees),const DeepCollectionEquality().hash(_sentKeys));
}

@override
String toString() {
    return 'UpdateMeetingDto(title: $title, description: $description, location: $location, startsAt: $startsAt, endsAt: $endsAt, projectId: $projectId, attendees: $attendees, sentKeys: $sentKeys)';
}


}

/// @nodoc
abstract mixin class _$UpdateMeetingDtoCopyWith<$Res> implements $UpdateMeetingDtoCopyWith<$Res> {
  factory _$UpdateMeetingDtoCopyWith(_UpdateMeetingDto value, $Res Function(_UpdateMeetingDto) _then) = __$UpdateMeetingDtoCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? description, String? location, String? startsAt, String? endsAt, int? projectId, List<AttendeeDto>? attendees,@JsonKey(includeFromJson: false, includeToJson: false) Set<String> sentKeys
});




}
/// @nodoc
class __$UpdateMeetingDtoCopyWithImpl<$Res>
    implements _$UpdateMeetingDtoCopyWith<$Res> {
  __$UpdateMeetingDtoCopyWithImpl(this._self, this._then);

  final _UpdateMeetingDto _self;
  final $Res Function(_UpdateMeetingDto) _then;

/// Create a copy of UpdateMeetingDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? description = freezed,Object? location = freezed,Object? startsAt = freezed,Object? endsAt = freezed,Object? projectId = freezed,Object? attendees = freezed,Object? sentKeys = null,}) {
  return _then(_UpdateMeetingDto(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: freezed == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as String?,endsAt: freezed == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as String?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,attendees: freezed == attendees ? _self._attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<AttendeeDto>?,sentKeys: null == sentKeys ? _self._sentKeys : sentKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on

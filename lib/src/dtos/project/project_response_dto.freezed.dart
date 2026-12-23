// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProjectDepartmentDto {

 int get id; String get name;
/// Create a copy of ProjectDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectDepartmentDtoCopyWith<ProjectDepartmentDto> get copyWith => _$ProjectDepartmentDtoCopyWithImpl<ProjectDepartmentDto>(this as ProjectDepartmentDto, _$identity);

  /// Serializes this ProjectDepartmentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProjectDepartmentDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectDepartmentDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProjectDepartmentDto;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as ProjectDepartmentDto;
  return 'ProjectDepartmentDto(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ProjectDepartmentDtoCopyWith<$Res>  {
  factory $ProjectDepartmentDtoCopyWith(ProjectDepartmentDto value, $Res Function(ProjectDepartmentDto) _then) = _$ProjectDepartmentDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class _$ProjectDepartmentDtoCopyWithImpl<$Res>
    implements $ProjectDepartmentDtoCopyWith<$Res> {
  _$ProjectDepartmentDtoCopyWithImpl(this._self, this._then);

  final ProjectDepartmentDto _self;
  final $Res Function(ProjectDepartmentDto) _then;

/// Create a copy of ProjectDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(ProjectDepartmentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectDepartmentDto].
extension ProjectDepartmentDtoPatterns on ProjectDepartmentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectDepartmentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectDepartmentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectDepartmentDto value)  $default,){
final _that = this;
switch (_that) {
case _ProjectDepartmentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectDepartmentDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectDepartmentDto() when $default != null:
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
case _ProjectDepartmentDto() when $default != null:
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
case _ProjectDepartmentDto():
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
case _ProjectDepartmentDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectDepartmentDto implements ProjectDepartmentDto {
  const _ProjectDepartmentDto({required this.id, required this.name});
  factory _ProjectDepartmentDto.fromJson(Map<String, dynamic> json) => _$ProjectDepartmentDtoFromJson(json);

@override final  int id;
@override final  String name;

/// Create a copy of ProjectDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectDepartmentDtoCopyWith<_ProjectDepartmentDto> get copyWith => __$ProjectDepartmentDtoCopyWithImpl<_ProjectDepartmentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectDepartmentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectDepartmentDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'ProjectDepartmentDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ProjectDepartmentDtoCopyWith<$Res> implements $ProjectDepartmentDtoCopyWith<$Res> {
  factory _$ProjectDepartmentDtoCopyWith(_ProjectDepartmentDto value, $Res Function(_ProjectDepartmentDto) _then) = __$ProjectDepartmentDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class __$ProjectDepartmentDtoCopyWithImpl<$Res>
    implements _$ProjectDepartmentDtoCopyWith<$Res> {
  __$ProjectDepartmentDtoCopyWithImpl(this._self, this._then);

  final _ProjectDepartmentDto _self;
  final $Res Function(_ProjectDepartmentDto) _then;

/// Create a copy of ProjectDepartmentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_ProjectDepartmentDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProjectLeadDto {

 int get id; String get name; String get email;
/// Create a copy of ProjectLeadDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectLeadDtoCopyWith<ProjectLeadDto> get copyWith => _$ProjectLeadDtoCopyWithImpl<ProjectLeadDto>(this as ProjectLeadDto, _$identity);

  /// Serializes this ProjectLeadDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProjectLeadDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectLeadDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProjectLeadDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.email);
}

@override
String toString() {
  final _this = this as ProjectLeadDto;
  return 'ProjectLeadDto(id: ${_this.id}, name: ${_this.name}, email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $ProjectLeadDtoCopyWith<$Res>  {
  factory $ProjectLeadDtoCopyWith(ProjectLeadDto value, $Res Function(ProjectLeadDto) _then) = _$ProjectLeadDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String email
});




}
/// @nodoc
class _$ProjectLeadDtoCopyWithImpl<$Res>
    implements $ProjectLeadDtoCopyWith<$Res> {
  _$ProjectLeadDtoCopyWithImpl(this._self, this._then);

  final ProjectLeadDto _self;
  final $Res Function(ProjectLeadDto) _then;

/// Create a copy of ProjectLeadDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? email = null,}) {
  return _then(ProjectLeadDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectLeadDto].
extension ProjectLeadDtoPatterns on ProjectLeadDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectLeadDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectLeadDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectLeadDto value)  $default,){
final _that = this;
switch (_that) {
case _ProjectLeadDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectLeadDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectLeadDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String email)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectLeadDto() when $default != null:
return $default(_that.id,_that.name,_that.email);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String email)  $default,) {final _that = this;
switch (_that) {
case _ProjectLeadDto():
return $default(_that.id,_that.name,_that.email);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String email)?  $default,) {final _that = this;
switch (_that) {
case _ProjectLeadDto() when $default != null:
return $default(_that.id,_that.name,_that.email);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectLeadDto implements ProjectLeadDto {
  const _ProjectLeadDto({required this.id, required this.name, required this.email});
  factory _ProjectLeadDto.fromJson(Map<String, dynamic> json) => _$ProjectLeadDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  String email;

/// Create a copy of ProjectLeadDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectLeadDtoCopyWith<_ProjectLeadDto> get copyWith => __$ProjectLeadDtoCopyWithImpl<_ProjectLeadDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectLeadDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectLeadDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,email);
}

@override
String toString() {
    return 'ProjectLeadDto(id: $id, name: $name, email: $email)';
}


}

/// @nodoc
abstract mixin class _$ProjectLeadDtoCopyWith<$Res> implements $ProjectLeadDtoCopyWith<$Res> {
  factory _$ProjectLeadDtoCopyWith(_ProjectLeadDto value, $Res Function(_ProjectLeadDto) _then) = __$ProjectLeadDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String email
});




}
/// @nodoc
class __$ProjectLeadDtoCopyWithImpl<$Res>
    implements _$ProjectLeadDtoCopyWith<$Res> {
  __$ProjectLeadDtoCopyWithImpl(this._self, this._then);

  final _ProjectLeadDto _self;
  final $Res Function(_ProjectLeadDto) _then;

/// Create a copy of ProjectLeadDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? email = null,}) {
  return _then(_ProjectLeadDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ProjectResponseDto {

 int get id; String get name; String? get description; ProjectStatus get status; ProjectPriority get priority; String? get startDate; String? get dueDate; ProjectDepartmentDto? get department; ProjectLeadDto? get lead; DateTime get createdAt; DateTime? get updatedAt; List<AttachmentResponseDto> get attachments;
/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectResponseDtoCopyWith<ProjectResponseDto> get copyWith => _$ProjectResponseDtoCopyWithImpl<ProjectResponseDto>(this as ProjectResponseDto, _$identity);

  /// Serializes this ProjectResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProjectResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.department, _this.department) || other.department == _this.department)&&(identical(other.lead, _this.lead) || other.lead == _this.lead)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProjectResponseDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.status,_this.priority,_this.startDate,_this.dueDate,_this.department,_this.lead,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.attachments));
}

@override
String toString() {
  final _this = this as ProjectResponseDto;
  return 'ProjectResponseDto(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, status: ${_this.status}, priority: ${_this.priority}, startDate: ${_this.startDate}, dueDate: ${_this.dueDate}, department: ${_this.department}, lead: ${_this.lead}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, attachments: ${_this.attachments})';
}


}

/// @nodoc
abstract mixin class $ProjectResponseDtoCopyWith<$Res>  {
  factory $ProjectResponseDtoCopyWith(ProjectResponseDto value, $Res Function(ProjectResponseDto) _then) = _$ProjectResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? description, ProjectStatus status, ProjectPriority priority, String? startDate, String? dueDate, ProjectDepartmentDto? department, ProjectLeadDto? lead, DateTime createdAt, DateTime? updatedAt, List<AttachmentResponseDto> attachments
});


$ProjectDepartmentDtoCopyWith<$Res>? get department;$ProjectLeadDtoCopyWith<$Res>? get lead;

}
/// @nodoc
class _$ProjectResponseDtoCopyWithImpl<$Res>
    implements $ProjectResponseDtoCopyWith<$Res> {
  _$ProjectResponseDtoCopyWithImpl(this._self, this._then);

  final ProjectResponseDto _self;
  final $Res Function(ProjectResponseDto) _then;

/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? startDate = freezed,Object? dueDate = freezed,Object? department = freezed,Object? lead = freezed,Object? createdAt = null,Object? updatedAt = freezed,Object? attachments = null,}) {
  return _then(ProjectResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as ProjectDepartmentDto?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as ProjectLeadDto?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<AttachmentResponseDto>,
  ));
}
/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectDepartmentDtoCopyWith<$Res>? get department {
    if (_self.department == null) {
    return null;
  }

  return $ProjectDepartmentDtoCopyWith<$Res>(_self.department!, (value) {
    return _then(_self.copyWith(department: value));
  });
}/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectLeadDtoCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $ProjectLeadDtoCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProjectResponseDto].
extension ProjectResponseDtoPatterns on ProjectResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ProjectResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? description,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate,  ProjectDepartmentDto? department,  ProjectLeadDto? lead,  DateTime createdAt,  DateTime? updatedAt,  List<AttachmentResponseDto> attachments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectResponseDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.department,_that.lead,_that.createdAt,_that.updatedAt,_that.attachments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? description,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate,  ProjectDepartmentDto? department,  ProjectLeadDto? lead,  DateTime createdAt,  DateTime? updatedAt,  List<AttachmentResponseDto> attachments)  $default,) {final _that = this;
switch (_that) {
case _ProjectResponseDto():
return $default(_that.id,_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.department,_that.lead,_that.createdAt,_that.updatedAt,_that.attachments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? description,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate,  ProjectDepartmentDto? department,  ProjectLeadDto? lead,  DateTime createdAt,  DateTime? updatedAt,  List<AttachmentResponseDto> attachments)?  $default,) {final _that = this;
switch (_that) {
case _ProjectResponseDto() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.department,_that.lead,_that.createdAt,_that.updatedAt,_that.attachments);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ProjectResponseDto implements ProjectResponseDto {
  const _ProjectResponseDto({required this.id, required this.name, this.description, required this.status, required this.priority, this.startDate, this.dueDate, this.department, this.lead, required this.createdAt, this.updatedAt,  List<AttachmentResponseDto> attachments = const <AttachmentResponseDto>[]}): _attachments = attachments;
  factory _ProjectResponseDto.fromJson(Map<String, dynamic> json) => _$ProjectResponseDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? description;
@override final  ProjectStatus status;
@override final  ProjectPriority priority;
@override final  String? startDate;
@override final  String? dueDate;
@override final  ProjectDepartmentDto? department;
@override final  ProjectLeadDto? lead;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;
 final  List<AttachmentResponseDto> _attachments;
@override@JsonKey() List<AttachmentResponseDto> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}


/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectResponseDtoCopyWith<_ProjectResponseDto> get copyWith => __$ProjectResponseDtoCopyWithImpl<_ProjectResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.department, department) || other.department == department)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.attachments, _attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,status,priority,startDate,dueDate,department,lead,createdAt,updatedAt,const DeepCollectionEquality().hash(_attachments));
}

@override
String toString() {
    return 'ProjectResponseDto(id: $id, name: $name, description: $description, status: $status, priority: $priority, startDate: $startDate, dueDate: $dueDate, department: $department, lead: $lead, createdAt: $createdAt, updatedAt: $updatedAt, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class _$ProjectResponseDtoCopyWith<$Res> implements $ProjectResponseDtoCopyWith<$Res> {
  factory _$ProjectResponseDtoCopyWith(_ProjectResponseDto value, $Res Function(_ProjectResponseDto) _then) = __$ProjectResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? description, ProjectStatus status, ProjectPriority priority, String? startDate, String? dueDate, ProjectDepartmentDto? department, ProjectLeadDto? lead, DateTime createdAt, DateTime? updatedAt, List<AttachmentResponseDto> attachments
});


@override $ProjectDepartmentDtoCopyWith<$Res>? get department;@override $ProjectLeadDtoCopyWith<$Res>? get lead;

}
/// @nodoc
class __$ProjectResponseDtoCopyWithImpl<$Res>
    implements _$ProjectResponseDtoCopyWith<$Res> {
  __$ProjectResponseDtoCopyWithImpl(this._self, this._then);

  final _ProjectResponseDto _self;
  final $Res Function(_ProjectResponseDto) _then;

/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? startDate = freezed,Object? dueDate = freezed,Object? department = freezed,Object? lead = freezed,Object? createdAt = null,Object? updatedAt = freezed,Object? attachments = null,}) {
  return _then(_ProjectResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,department: freezed == department ? _self.department : department // ignore: cast_nullable_to_non_nullable
as ProjectDepartmentDto?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as ProjectLeadDto?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attachments: null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<AttachmentResponseDto>,
  ));
}

/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectDepartmentDtoCopyWith<$Res>? get department {
    if (_self.department == null) {
    return null;
  }

  return $ProjectDepartmentDtoCopyWith<$Res>(_self.department!, (value) {
    return _then(_self.copyWith(department: value));
  });
}/// Create a copy of ProjectResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProjectLeadDtoCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $ProjectLeadDtoCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}
}

// dart format on

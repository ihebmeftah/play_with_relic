// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TaskProjectDto {

 int get id; String get name;
/// Create a copy of TaskProjectDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskProjectDtoCopyWith<TaskProjectDto> get copyWith => _$TaskProjectDtoCopyWithImpl<TaskProjectDto>(this as TaskProjectDto, _$identity);

  /// Serializes this TaskProjectDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskProjectDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskProjectDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskProjectDto;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as TaskProjectDto;
  return 'TaskProjectDto(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $TaskProjectDtoCopyWith<$Res>  {
  factory $TaskProjectDtoCopyWith(TaskProjectDto value, $Res Function(TaskProjectDto) _then) = _$TaskProjectDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class _$TaskProjectDtoCopyWithImpl<$Res>
    implements $TaskProjectDtoCopyWith<$Res> {
  _$TaskProjectDtoCopyWithImpl(this._self, this._then);

  final TaskProjectDto _self;
  final $Res Function(TaskProjectDto) _then;

/// Create a copy of TaskProjectDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,}) {
  return _then(TaskProjectDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskProjectDto].
extension TaskProjectDtoPatterns on TaskProjectDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskProjectDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskProjectDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskProjectDto value)  $default,){
final _that = this;
switch (_that) {
case _TaskProjectDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskProjectDto value)?  $default,){
final _that = this;
switch (_that) {
case _TaskProjectDto() when $default != null:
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
case _TaskProjectDto() when $default != null:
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
case _TaskProjectDto():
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
case _TaskProjectDto() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskProjectDto implements TaskProjectDto {
  const _TaskProjectDto({required this.id, required this.name});
  factory _TaskProjectDto.fromJson(Map<String, dynamic> json) => _$TaskProjectDtoFromJson(json);

@override final  int id;
@override final  String name;

/// Create a copy of TaskProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskProjectDtoCopyWith<_TaskProjectDto> get copyWith => __$TaskProjectDtoCopyWithImpl<_TaskProjectDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskProjectDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskProjectDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'TaskProjectDto(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$TaskProjectDtoCopyWith<$Res> implements $TaskProjectDtoCopyWith<$Res> {
  factory _$TaskProjectDtoCopyWith(_TaskProjectDto value, $Res Function(_TaskProjectDto) _then) = __$TaskProjectDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name
});




}
/// @nodoc
class __$TaskProjectDtoCopyWithImpl<$Res>
    implements _$TaskProjectDtoCopyWith<$Res> {
  __$TaskProjectDtoCopyWithImpl(this._self, this._then);

  final _TaskProjectDto _self;
  final $Res Function(_TaskProjectDto) _then;

/// Create a copy of TaskProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,}) {
  return _then(_TaskProjectDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TaskAssigneeDto {

 int get id; String get name; String get email;
/// Create a copy of TaskAssigneeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskAssigneeDtoCopyWith<TaskAssigneeDto> get copyWith => _$TaskAssigneeDtoCopyWithImpl<TaskAssigneeDto>(this as TaskAssigneeDto, _$identity);

  /// Serializes this TaskAssigneeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskAssigneeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskAssigneeDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskAssigneeDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.email);
}

@override
String toString() {
  final _this = this as TaskAssigneeDto;
  return 'TaskAssigneeDto(id: ${_this.id}, name: ${_this.name}, email: ${_this.email})';
}


}

/// @nodoc
abstract mixin class $TaskAssigneeDtoCopyWith<$Res>  {
  factory $TaskAssigneeDtoCopyWith(TaskAssigneeDto value, $Res Function(TaskAssigneeDto) _then) = _$TaskAssigneeDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String email
});




}
/// @nodoc
class _$TaskAssigneeDtoCopyWithImpl<$Res>
    implements $TaskAssigneeDtoCopyWith<$Res> {
  _$TaskAssigneeDtoCopyWithImpl(this._self, this._then);

  final TaskAssigneeDto _self;
  final $Res Function(TaskAssigneeDto) _then;

/// Create a copy of TaskAssigneeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? email = null,}) {
  return _then(TaskAssigneeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskAssigneeDto].
extension TaskAssigneeDtoPatterns on TaskAssigneeDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskAssigneeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskAssigneeDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskAssigneeDto value)  $default,){
final _that = this;
switch (_that) {
case _TaskAssigneeDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskAssigneeDto value)?  $default,){
final _that = this;
switch (_that) {
case _TaskAssigneeDto() when $default != null:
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
case _TaskAssigneeDto() when $default != null:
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
case _TaskAssigneeDto():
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
case _TaskAssigneeDto() when $default != null:
return $default(_that.id,_that.name,_that.email);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskAssigneeDto implements TaskAssigneeDto {
  const _TaskAssigneeDto({required this.id, required this.name, required this.email});
  factory _TaskAssigneeDto.fromJson(Map<String, dynamic> json) => _$TaskAssigneeDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  String email;

/// Create a copy of TaskAssigneeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskAssigneeDtoCopyWith<_TaskAssigneeDto> get copyWith => __$TaskAssigneeDtoCopyWithImpl<_TaskAssigneeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskAssigneeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskAssigneeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,email);
}

@override
String toString() {
    return 'TaskAssigneeDto(id: $id, name: $name, email: $email)';
}


}

/// @nodoc
abstract mixin class _$TaskAssigneeDtoCopyWith<$Res> implements $TaskAssigneeDtoCopyWith<$Res> {
  factory _$TaskAssigneeDtoCopyWith(_TaskAssigneeDto value, $Res Function(_TaskAssigneeDto) _then) = __$TaskAssigneeDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String email
});




}
/// @nodoc
class __$TaskAssigneeDtoCopyWithImpl<$Res>
    implements _$TaskAssigneeDtoCopyWith<$Res> {
  __$TaskAssigneeDtoCopyWithImpl(this._self, this._then);

  final _TaskAssigneeDto _self;
  final $Res Function(_TaskAssigneeDto) _then;

/// Create a copy of TaskAssigneeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? email = null,}) {
  return _then(_TaskAssigneeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TaskResponseDto {

 int get id; String get title; String? get description; TaskStatus get status; TaskPriority get priority; String? get dueDate; TaskProjectDto? get project; TaskAssigneeDto? get assignee; DateTime get createdAt; DateTime? get updatedAt; List<AttachmentResponseDto> get attachments;
/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskResponseDtoCopyWith<TaskResponseDto> get copyWith => _$TaskResponseDtoCopyWithImpl<TaskResponseDto>(this as TaskResponseDto, _$identity);

  /// Serializes this TaskResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TaskResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.project, _this.project) || other.project == _this.project)&&(identical(other.assignee, _this.assignee) || other.assignee == _this.assignee)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TaskResponseDto;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.status,_this.priority,_this.dueDate,_this.project,_this.assignee,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.attachments));
}

@override
String toString() {
  final _this = this as TaskResponseDto;
  return 'TaskResponseDto(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, status: ${_this.status}, priority: ${_this.priority}, dueDate: ${_this.dueDate}, project: ${_this.project}, assignee: ${_this.assignee}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, attachments: ${_this.attachments})';
}


}

/// @nodoc
abstract mixin class $TaskResponseDtoCopyWith<$Res>  {
  factory $TaskResponseDtoCopyWith(TaskResponseDto value, $Res Function(TaskResponseDto) _then) = _$TaskResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, String title, String? description, TaskStatus status, TaskPriority priority, String? dueDate, TaskProjectDto? project, TaskAssigneeDto? assignee, DateTime createdAt, DateTime? updatedAt, List<AttachmentResponseDto> attachments
});


$TaskProjectDtoCopyWith<$Res>? get project;$TaskAssigneeDtoCopyWith<$Res>? get assignee;

}
/// @nodoc
class _$TaskResponseDtoCopyWithImpl<$Res>
    implements $TaskResponseDtoCopyWith<$Res> {
  _$TaskResponseDtoCopyWithImpl(this._self, this._then);

  final TaskResponseDto _self;
  final $Res Function(TaskResponseDto) _then;

/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? dueDate = freezed,Object? project = freezed,Object? assignee = freezed,Object? createdAt = null,Object? updatedAt = freezed,Object? attachments = null,}) {
  return _then(TaskResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as TaskProjectDto?,assignee: freezed == assignee ? _self.assignee : assignee // ignore: cast_nullable_to_non_nullable
as TaskAssigneeDto?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<AttachmentResponseDto>,
  ));
}
/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskProjectDtoCopyWith<$Res>? get project {
    if (_self.project == null) {
    return null;
  }

  return $TaskProjectDtoCopyWith<$Res>(_self.project!, (value) {
    return _then(_self.copyWith(project: value));
  });
}/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskAssigneeDtoCopyWith<$Res>? get assignee {
    if (_self.assignee == null) {
    return null;
  }

  return $TaskAssigneeDtoCopyWith<$Res>(_self.assignee!, (value) {
    return _then(_self.copyWith(assignee: value));
  });
}
}


/// Adds pattern-matching-related methods to [TaskResponseDto].
extension TaskResponseDtoPatterns on TaskResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _TaskResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _TaskResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String? description,  TaskStatus status,  TaskPriority priority,  String? dueDate,  TaskProjectDto? project,  TaskAssigneeDto? assignee,  DateTime createdAt,  DateTime? updatedAt,  List<AttachmentResponseDto> attachments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskResponseDto() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.project,_that.assignee,_that.createdAt,_that.updatedAt,_that.attachments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String? description,  TaskStatus status,  TaskPriority priority,  String? dueDate,  TaskProjectDto? project,  TaskAssigneeDto? assignee,  DateTime createdAt,  DateTime? updatedAt,  List<AttachmentResponseDto> attachments)  $default,) {final _that = this;
switch (_that) {
case _TaskResponseDto():
return $default(_that.id,_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.project,_that.assignee,_that.createdAt,_that.updatedAt,_that.attachments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String? description,  TaskStatus status,  TaskPriority priority,  String? dueDate,  TaskProjectDto? project,  TaskAssigneeDto? assignee,  DateTime createdAt,  DateTime? updatedAt,  List<AttachmentResponseDto> attachments)?  $default,) {final _that = this;
switch (_that) {
case _TaskResponseDto() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.project,_that.assignee,_that.createdAt,_that.updatedAt,_that.attachments);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _TaskResponseDto implements TaskResponseDto {
  const _TaskResponseDto({required this.id, required this.title, this.description, required this.status, required this.priority, this.dueDate, this.project, this.assignee, required this.createdAt, this.updatedAt,  List<AttachmentResponseDto> attachments = const <AttachmentResponseDto>[]}): _attachments = attachments;
  factory _TaskResponseDto.fromJson(Map<String, dynamic> json) => _$TaskResponseDtoFromJson(json);

@override final  int id;
@override final  String title;
@override final  String? description;
@override final  TaskStatus status;
@override final  TaskPriority priority;
@override final  String? dueDate;
@override final  TaskProjectDto? project;
@override final  TaskAssigneeDto? assignee;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;
 final  List<AttachmentResponseDto> _attachments;
@override@JsonKey() List<AttachmentResponseDto> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}


/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskResponseDtoCopyWith<_TaskResponseDto> get copyWith => __$TaskResponseDtoCopyWithImpl<_TaskResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.project, project) || other.project == project)&&(identical(other.assignee, assignee) || other.assignee == assignee)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.attachments, _attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,status,priority,dueDate,project,assignee,createdAt,updatedAt,const DeepCollectionEquality().hash(_attachments));
}

@override
String toString() {
    return 'TaskResponseDto(id: $id, title: $title, description: $description, status: $status, priority: $priority, dueDate: $dueDate, project: $project, assignee: $assignee, createdAt: $createdAt, updatedAt: $updatedAt, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class _$TaskResponseDtoCopyWith<$Res> implements $TaskResponseDtoCopyWith<$Res> {
  factory _$TaskResponseDtoCopyWith(_TaskResponseDto value, $Res Function(_TaskResponseDto) _then) = __$TaskResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String? description, TaskStatus status, TaskPriority priority, String? dueDate, TaskProjectDto? project, TaskAssigneeDto? assignee, DateTime createdAt, DateTime? updatedAt, List<AttachmentResponseDto> attachments
});


@override $TaskProjectDtoCopyWith<$Res>? get project;@override $TaskAssigneeDtoCopyWith<$Res>? get assignee;

}
/// @nodoc
class __$TaskResponseDtoCopyWithImpl<$Res>
    implements _$TaskResponseDtoCopyWith<$Res> {
  __$TaskResponseDtoCopyWithImpl(this._self, this._then);

  final _TaskResponseDto _self;
  final $Res Function(_TaskResponseDto) _then;

/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? dueDate = freezed,Object? project = freezed,Object? assignee = freezed,Object? createdAt = null,Object? updatedAt = freezed,Object? attachments = null,}) {
  return _then(_TaskResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,project: freezed == project ? _self.project : project // ignore: cast_nullable_to_non_nullable
as TaskProjectDto?,assignee: freezed == assignee ? _self.assignee : assignee // ignore: cast_nullable_to_non_nullable
as TaskAssigneeDto?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attachments: null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<AttachmentResponseDto>,
  ));
}

/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskProjectDtoCopyWith<$Res>? get project {
    if (_self.project == null) {
    return null;
  }

  return $TaskProjectDtoCopyWith<$Res>(_self.project!, (value) {
    return _then(_self.copyWith(project: value));
  });
}/// Create a copy of TaskResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TaskAssigneeDtoCopyWith<$Res>? get assignee {
    if (_self.assignee == null) {
    return null;
  }

  return $TaskAssigneeDtoCopyWith<$Res>(_self.assignee!, (value) {
    return _then(_self.copyWith(assignee: value));
  });
}
}

// dart format on

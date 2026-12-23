// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_task_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateTaskDto {

 String get title; String? get description; TaskStatus get status; TaskPriority get priority; String? get dueDate; int? get projectId; int? get assigneeId;/// The caller's staged uploads to attach.
 List<int> get attachmentIds;
/// Create a copy of CreateTaskDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateTaskDtoCopyWith<CreateTaskDto> get copyWith => _$CreateTaskDtoCopyWithImpl<CreateTaskDto>(this as CreateTaskDto, _$identity);

  /// Serializes this CreateTaskDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateTaskDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateTaskDto&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&const DeepCollectionEquality().equals(other.attachmentIds, _this.attachmentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateTaskDto;
  return Object.hash(runtimeType,_this.title,_this.description,_this.status,_this.priority,_this.dueDate,_this.projectId,_this.assigneeId,const DeepCollectionEquality().hash(_this.attachmentIds));
}

@override
String toString() {
  final _this = this as CreateTaskDto;
  return 'CreateTaskDto(title: ${_this.title}, description: ${_this.description}, status: ${_this.status}, priority: ${_this.priority}, dueDate: ${_this.dueDate}, projectId: ${_this.projectId}, assigneeId: ${_this.assigneeId}, attachmentIds: ${_this.attachmentIds})';
}


}

/// @nodoc
abstract mixin class $CreateTaskDtoCopyWith<$Res>  {
  factory $CreateTaskDtoCopyWith(CreateTaskDto value, $Res Function(CreateTaskDto) _then) = _$CreateTaskDtoCopyWithImpl;
@useResult
$Res call({
 String title, String? description, TaskStatus status, TaskPriority priority, String? dueDate, int? projectId, int? assigneeId, List<int> attachmentIds
});




}
/// @nodoc
class _$CreateTaskDtoCopyWithImpl<$Res>
    implements $CreateTaskDtoCopyWith<$Res> {
  _$CreateTaskDtoCopyWithImpl(this._self, this._then);

  final CreateTaskDto _self;
  final $Res Function(CreateTaskDto) _then;

/// Create a copy of CreateTaskDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? dueDate = freezed,Object? projectId = freezed,Object? assigneeId = freezed,Object? attachmentIds = null,}) {
  return _then(CreateTaskDto(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,attachmentIds: null == attachmentIds ? _self.attachmentIds : attachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateTaskDto].
extension CreateTaskDtoPatterns on CreateTaskDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateTaskDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateTaskDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateTaskDto value)  $default,){
final _that = this;
switch (_that) {
case _CreateTaskDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateTaskDto value)?  $default,){
final _that = this;
switch (_that) {
case _CreateTaskDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? description,  TaskStatus status,  TaskPriority priority,  String? dueDate,  int? projectId,  int? assigneeId,  List<int> attachmentIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateTaskDto() when $default != null:
return $default(_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.projectId,_that.assigneeId,_that.attachmentIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? description,  TaskStatus status,  TaskPriority priority,  String? dueDate,  int? projectId,  int? assigneeId,  List<int> attachmentIds)  $default,) {final _that = this;
switch (_that) {
case _CreateTaskDto():
return $default(_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.projectId,_that.assigneeId,_that.attachmentIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? description,  TaskStatus status,  TaskPriority priority,  String? dueDate,  int? projectId,  int? assigneeId,  List<int> attachmentIds)?  $default,) {final _that = this;
switch (_that) {
case _CreateTaskDto() when $default != null:
return $default(_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.projectId,_that.assigneeId,_that.attachmentIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateTaskDto implements CreateTaskDto {
  const _CreateTaskDto({required this.title, this.description, this.status = TaskStatus.todo, this.priority = TaskPriority.medium, this.dueDate, this.projectId, this.assigneeId,  List<int> attachmentIds = const <int>[]}): _attachmentIds = attachmentIds;
  factory _CreateTaskDto.fromJson(Map<String, dynamic> json) => _$CreateTaskDtoFromJson(json);

@override final  String title;
@override final  String? description;
@override@JsonKey() final  TaskStatus status;
@override@JsonKey() final  TaskPriority priority;
@override final  String? dueDate;
@override final  int? projectId;
@override final  int? assigneeId;
/// The caller's staged uploads to attach.
 final  List<int> _attachmentIds;
/// The caller's staged uploads to attach.
@override@JsonKey() List<int> get attachmentIds {
  if (_attachmentIds is EqualUnmodifiableListView) return _attachmentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachmentIds);
}


/// Create a copy of CreateTaskDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateTaskDtoCopyWith<_CreateTaskDto> get copyWith => __$CreateTaskDtoCopyWithImpl<_CreateTaskDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateTaskDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateTaskDto&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&const DeepCollectionEquality().equals(other.attachmentIds, _attachmentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,description,status,priority,dueDate,projectId,assigneeId,const DeepCollectionEquality().hash(_attachmentIds));
}

@override
String toString() {
    return 'CreateTaskDto(title: $title, description: $description, status: $status, priority: $priority, dueDate: $dueDate, projectId: $projectId, assigneeId: $assigneeId, attachmentIds: $attachmentIds)';
}


}

/// @nodoc
abstract mixin class _$CreateTaskDtoCopyWith<$Res> implements $CreateTaskDtoCopyWith<$Res> {
  factory _$CreateTaskDtoCopyWith(_CreateTaskDto value, $Res Function(_CreateTaskDto) _then) = __$CreateTaskDtoCopyWithImpl;
@override @useResult
$Res call({
 String title, String? description, TaskStatus status, TaskPriority priority, String? dueDate, int? projectId, int? assigneeId, List<int> attachmentIds
});




}
/// @nodoc
class __$CreateTaskDtoCopyWithImpl<$Res>
    implements _$CreateTaskDtoCopyWith<$Res> {
  __$CreateTaskDtoCopyWithImpl(this._self, this._then);

  final _CreateTaskDto _self;
  final $Res Function(_CreateTaskDto) _then;

/// Create a copy of CreateTaskDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? dueDate = freezed,Object? projectId = freezed,Object? assigneeId = freezed,Object? attachmentIds = null,}) {
  return _then(_CreateTaskDto(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,attachmentIds: null == attachmentIds ? _self._attachmentIds : attachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on

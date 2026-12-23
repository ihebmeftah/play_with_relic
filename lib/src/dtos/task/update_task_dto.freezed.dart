// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_task_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateTaskDto {

 String? get title; String? get description; TaskStatus? get status; TaskPriority? get priority; String? get dueDate; int? get projectId; int? get assigneeId;/// The caller's staged uploads to attach.
 List<int> get addAttachmentIds;/// Attachments of this task to delete.
 List<int> get removeAttachmentIds;/// Keys present in the body: for nullable fields, present + `null`
/// means "clear", absent means "unchanged".
@JsonKey(includeFromJson: false, includeToJson: false) Set<String> get sentKeys;
/// Create a copy of UpdateTaskDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateTaskDtoCopyWith<UpdateTaskDto> get copyWith => _$UpdateTaskDtoCopyWithImpl<UpdateTaskDto>(this as UpdateTaskDto, _$identity);

  /// Serializes this UpdateTaskDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateTaskDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateTaskDto&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&const DeepCollectionEquality().equals(other.addAttachmentIds, _this.addAttachmentIds)&&const DeepCollectionEquality().equals(other.removeAttachmentIds, _this.removeAttachmentIds)&&const DeepCollectionEquality().equals(other.sentKeys, _this.sentKeys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateTaskDto;
  return Object.hash(runtimeType,_this.title,_this.description,_this.status,_this.priority,_this.dueDate,_this.projectId,_this.assigneeId,const DeepCollectionEquality().hash(_this.addAttachmentIds),const DeepCollectionEquality().hash(_this.removeAttachmentIds),const DeepCollectionEquality().hash(_this.sentKeys));
}

@override
String toString() {
  final _this = this as UpdateTaskDto;
  return 'UpdateTaskDto(title: ${_this.title}, description: ${_this.description}, status: ${_this.status}, priority: ${_this.priority}, dueDate: ${_this.dueDate}, projectId: ${_this.projectId}, assigneeId: ${_this.assigneeId}, addAttachmentIds: ${_this.addAttachmentIds}, removeAttachmentIds: ${_this.removeAttachmentIds}, sentKeys: ${_this.sentKeys})';
}


}

/// @nodoc
abstract mixin class $UpdateTaskDtoCopyWith<$Res>  {
  factory $UpdateTaskDtoCopyWith(UpdateTaskDto value, $Res Function(UpdateTaskDto) _then) = _$UpdateTaskDtoCopyWithImpl;
@useResult
$Res call({
 String? title, String? description, TaskStatus? status, TaskPriority? priority, String? dueDate, int? projectId, int? assigneeId, List<int> addAttachmentIds, List<int> removeAttachmentIds,@JsonKey(includeFromJson: false, includeToJson: false) Set<String> sentKeys
});




}
/// @nodoc
class _$UpdateTaskDtoCopyWithImpl<$Res>
    implements $UpdateTaskDtoCopyWith<$Res> {
  _$UpdateTaskDtoCopyWithImpl(this._self, this._then);

  final UpdateTaskDto _self;
  final $Res Function(UpdateTaskDto) _then;

/// Create a copy of UpdateTaskDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? description = freezed,Object? status = freezed,Object? priority = freezed,Object? dueDate = freezed,Object? projectId = freezed,Object? assigneeId = freezed,Object? addAttachmentIds = null,Object? removeAttachmentIds = null,Object? sentKeys = null,}) {
  return _then(UpdateTaskDto(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,addAttachmentIds: null == addAttachmentIds ? _self.addAttachmentIds : addAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,removeAttachmentIds: null == removeAttachmentIds ? _self.removeAttachmentIds : removeAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,sentKeys: null == sentKeys ? _self.sentKeys : sentKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateTaskDto].
extension UpdateTaskDtoPatterns on UpdateTaskDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateTaskDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateTaskDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateTaskDto value)  $default,){
final _that = this;
switch (_that) {
case _UpdateTaskDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateTaskDto value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateTaskDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? title,  String? description,  TaskStatus? status,  TaskPriority? priority,  String? dueDate,  int? projectId,  int? assigneeId,  List<int> addAttachmentIds,  List<int> removeAttachmentIds, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateTaskDto() when $default != null:
return $default(_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.projectId,_that.assigneeId,_that.addAttachmentIds,_that.removeAttachmentIds,_that.sentKeys);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? title,  String? description,  TaskStatus? status,  TaskPriority? priority,  String? dueDate,  int? projectId,  int? assigneeId,  List<int> addAttachmentIds,  List<int> removeAttachmentIds, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)  $default,) {final _that = this;
switch (_that) {
case _UpdateTaskDto():
return $default(_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.projectId,_that.assigneeId,_that.addAttachmentIds,_that.removeAttachmentIds,_that.sentKeys);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? title,  String? description,  TaskStatus? status,  TaskPriority? priority,  String? dueDate,  int? projectId,  int? assigneeId,  List<int> addAttachmentIds,  List<int> removeAttachmentIds, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)?  $default,) {final _that = this;
switch (_that) {
case _UpdateTaskDto() when $default != null:
return $default(_that.title,_that.description,_that.status,_that.priority,_that.dueDate,_that.projectId,_that.assigneeId,_that.addAttachmentIds,_that.removeAttachmentIds,_that.sentKeys);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateTaskDto extends UpdateTaskDto {
  const _UpdateTaskDto({this.title, this.description, this.status, this.priority, this.dueDate, this.projectId, this.assigneeId,  List<int> addAttachmentIds = const <int>[],  List<int> removeAttachmentIds = const <int>[], @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys = const <String>{}}): _addAttachmentIds = addAttachmentIds,_removeAttachmentIds = removeAttachmentIds,_sentKeys = sentKeys,super._();
  factory _UpdateTaskDto.fromJson(Map<String, dynamic> json) => _$UpdateTaskDtoFromJson(json);

@override final  String? title;
@override final  String? description;
@override final  TaskStatus? status;
@override final  TaskPriority? priority;
@override final  String? dueDate;
@override final  int? projectId;
@override final  int? assigneeId;
/// The caller's staged uploads to attach.
 final  List<int> _addAttachmentIds;
/// The caller's staged uploads to attach.
@override@JsonKey() List<int> get addAttachmentIds {
  if (_addAttachmentIds is EqualUnmodifiableListView) return _addAttachmentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addAttachmentIds);
}

/// Attachments of this task to delete.
 final  List<int> _removeAttachmentIds;
/// Attachments of this task to delete.
@override@JsonKey() List<int> get removeAttachmentIds {
  if (_removeAttachmentIds is EqualUnmodifiableListView) return _removeAttachmentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_removeAttachmentIds);
}

/// Keys present in the body: for nullable fields, present + `null`
/// means "clear", absent means "unchanged".
 final  Set<String> _sentKeys;
/// Keys present in the body: for nullable fields, present + `null`
/// means "clear", absent means "unchanged".
@override@JsonKey(includeFromJson: false, includeToJson: false) Set<String> get sentKeys {
  if (_sentKeys is EqualUnmodifiableSetView) return _sentKeys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_sentKeys);
}


/// Create a copy of UpdateTaskDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateTaskDtoCopyWith<_UpdateTaskDto> get copyWith => __$UpdateTaskDtoCopyWithImpl<_UpdateTaskDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateTaskDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateTaskDto&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&const DeepCollectionEquality().equals(other.addAttachmentIds, _addAttachmentIds)&&const DeepCollectionEquality().equals(other.removeAttachmentIds, _removeAttachmentIds)&&const DeepCollectionEquality().equals(other.sentKeys, _sentKeys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,title,description,status,priority,dueDate,projectId,assigneeId,const DeepCollectionEquality().hash(_addAttachmentIds),const DeepCollectionEquality().hash(_removeAttachmentIds),const DeepCollectionEquality().hash(_sentKeys));
}

@override
String toString() {
    return 'UpdateTaskDto(title: $title, description: $description, status: $status, priority: $priority, dueDate: $dueDate, projectId: $projectId, assigneeId: $assigneeId, addAttachmentIds: $addAttachmentIds, removeAttachmentIds: $removeAttachmentIds, sentKeys: $sentKeys)';
}


}

/// @nodoc
abstract mixin class _$UpdateTaskDtoCopyWith<$Res> implements $UpdateTaskDtoCopyWith<$Res> {
  factory _$UpdateTaskDtoCopyWith(_UpdateTaskDto value, $Res Function(_UpdateTaskDto) _then) = __$UpdateTaskDtoCopyWithImpl;
@override @useResult
$Res call({
 String? title, String? description, TaskStatus? status, TaskPriority? priority, String? dueDate, int? projectId, int? assigneeId, List<int> addAttachmentIds, List<int> removeAttachmentIds,@JsonKey(includeFromJson: false, includeToJson: false) Set<String> sentKeys
});




}
/// @nodoc
class __$UpdateTaskDtoCopyWithImpl<$Res>
    implements _$UpdateTaskDtoCopyWith<$Res> {
  __$UpdateTaskDtoCopyWithImpl(this._self, this._then);

  final _UpdateTaskDto _self;
  final $Res Function(_UpdateTaskDto) _then;

/// Create a copy of UpdateTaskDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? description = freezed,Object? status = freezed,Object? priority = freezed,Object? dueDate = freezed,Object? projectId = freezed,Object? assigneeId = freezed,Object? addAttachmentIds = null,Object? removeAttachmentIds = null,Object? sentKeys = null,}) {
  return _then(_UpdateTaskDto(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as TaskPriority?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as int?,addAttachmentIds: null == addAttachmentIds ? _self._addAttachmentIds : addAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,removeAttachmentIds: null == removeAttachmentIds ? _self._removeAttachmentIds : removeAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,sentKeys: null == sentKeys ? _self._sentKeys : sentKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on

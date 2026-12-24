// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calendar_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CalendarResponseDto {

 List<ProjectSummaryDto> get projects; List<TaskResponseDto> get tasks; List<MeetingResponseDto> get meetings;
/// Create a copy of CalendarResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarResponseDtoCopyWith<CalendarResponseDto> get copyWith => _$CalendarResponseDtoCopyWithImpl<CalendarResponseDto>(this as CalendarResponseDto, _$identity);

  /// Serializes this CalendarResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CalendarResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarResponseDto&&const DeepCollectionEquality().equals(other.projects, _this.projects)&&const DeepCollectionEquality().equals(other.tasks, _this.tasks)&&const DeepCollectionEquality().equals(other.meetings, _this.meetings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CalendarResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.projects),const DeepCollectionEquality().hash(_this.tasks),const DeepCollectionEquality().hash(_this.meetings));
}

@override
String toString() {
  final _this = this as CalendarResponseDto;
  return 'CalendarResponseDto(projects: ${_this.projects}, tasks: ${_this.tasks}, meetings: ${_this.meetings})';
}


}

/// @nodoc
abstract mixin class $CalendarResponseDtoCopyWith<$Res>  {
  factory $CalendarResponseDtoCopyWith(CalendarResponseDto value, $Res Function(CalendarResponseDto) _then) = _$CalendarResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<ProjectSummaryDto> projects, List<TaskResponseDto> tasks, List<MeetingResponseDto> meetings
});




}
/// @nodoc
class _$CalendarResponseDtoCopyWithImpl<$Res>
    implements $CalendarResponseDtoCopyWith<$Res> {
  _$CalendarResponseDtoCopyWithImpl(this._self, this._then);

  final CalendarResponseDto _self;
  final $Res Function(CalendarResponseDto) _then;

/// Create a copy of CalendarResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? projects = null,Object? tasks = null,Object? meetings = null,}) {
  return _then(CalendarResponseDto(
projects: null == projects ? _self.projects : projects // ignore: cast_nullable_to_non_nullable
as List<ProjectSummaryDto>,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskResponseDto>,meetings: null == meetings ? _self.meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<MeetingResponseDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarResponseDto].
extension CalendarResponseDtoPatterns on CalendarResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _CalendarResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProjectSummaryDto> projects,  List<TaskResponseDto> tasks,  List<MeetingResponseDto> meetings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarResponseDto() when $default != null:
return $default(_that.projects,_that.tasks,_that.meetings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProjectSummaryDto> projects,  List<TaskResponseDto> tasks,  List<MeetingResponseDto> meetings)  $default,) {final _that = this;
switch (_that) {
case _CalendarResponseDto():
return $default(_that.projects,_that.tasks,_that.meetings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProjectSummaryDto> projects,  List<TaskResponseDto> tasks,  List<MeetingResponseDto> meetings)?  $default,) {final _that = this;
switch (_that) {
case _CalendarResponseDto() when $default != null:
return $default(_that.projects,_that.tasks,_that.meetings);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _CalendarResponseDto implements CalendarResponseDto {
  const _CalendarResponseDto({required  List<ProjectSummaryDto> projects, required  List<TaskResponseDto> tasks, required  List<MeetingResponseDto> meetings}): _projects = projects,_tasks = tasks,_meetings = meetings;
  factory _CalendarResponseDto.fromJson(Map<String, dynamic> json) => _$CalendarResponseDtoFromJson(json);

 final  List<ProjectSummaryDto> _projects;
@override List<ProjectSummaryDto> get projects {
  if (_projects is EqualUnmodifiableListView) return _projects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_projects);
}

 final  List<TaskResponseDto> _tasks;
@override List<TaskResponseDto> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}

 final  List<MeetingResponseDto> _meetings;
@override List<MeetingResponseDto> get meetings {
  if (_meetings is EqualUnmodifiableListView) return _meetings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meetings);
}


/// Create a copy of CalendarResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarResponseDtoCopyWith<_CalendarResponseDto> get copyWith => __$CalendarResponseDtoCopyWithImpl<_CalendarResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CalendarResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarResponseDto&&const DeepCollectionEquality().equals(other.projects, _projects)&&const DeepCollectionEquality().equals(other.tasks, _tasks)&&const DeepCollectionEquality().equals(other.meetings, _meetings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_projects),const DeepCollectionEquality().hash(_tasks),const DeepCollectionEquality().hash(_meetings));
}

@override
String toString() {
    return 'CalendarResponseDto(projects: $projects, tasks: $tasks, meetings: $meetings)';
}


}

/// @nodoc
abstract mixin class _$CalendarResponseDtoCopyWith<$Res> implements $CalendarResponseDtoCopyWith<$Res> {
  factory _$CalendarResponseDtoCopyWith(_CalendarResponseDto value, $Res Function(_CalendarResponseDto) _then) = __$CalendarResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ProjectSummaryDto> projects, List<TaskResponseDto> tasks, List<MeetingResponseDto> meetings
});




}
/// @nodoc
class __$CalendarResponseDtoCopyWithImpl<$Res>
    implements _$CalendarResponseDtoCopyWith<$Res> {
  __$CalendarResponseDtoCopyWithImpl(this._self, this._then);

  final _CalendarResponseDto _self;
  final $Res Function(_CalendarResponseDto) _then;

/// Create a copy of CalendarResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? projects = null,Object? tasks = null,Object? meetings = null,}) {
  return _then(_CalendarResponseDto(
projects: null == projects ? _self._projects : projects // ignore: cast_nullable_to_non_nullable
as List<ProjectSummaryDto>,tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskResponseDto>,meetings: null == meetings ? _self._meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<MeetingResponseDto>,
  ));
}


}

// dart format on

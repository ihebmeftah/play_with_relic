// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project_summary_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProjectSummaryDto {

 int get id; String get name; ProjectStatus get status; ProjectPriority get priority; String? get startDate; String? get dueDate;
/// Create a copy of ProjectSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectSummaryDtoCopyWith<ProjectSummaryDto> get copyWith => _$ProjectSummaryDtoCopyWithImpl<ProjectSummaryDto>(this as ProjectSummaryDto, _$identity);

  /// Serializes this ProjectSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProjectSummaryDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProjectSummaryDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProjectSummaryDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.priority,_this.startDate,_this.dueDate);
}

@override
String toString() {
  final _this = this as ProjectSummaryDto;
  return 'ProjectSummaryDto(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, priority: ${_this.priority}, startDate: ${_this.startDate}, dueDate: ${_this.dueDate})';
}


}

/// @nodoc
abstract mixin class $ProjectSummaryDtoCopyWith<$Res>  {
  factory $ProjectSummaryDtoCopyWith(ProjectSummaryDto value, $Res Function(ProjectSummaryDto) _then) = _$ProjectSummaryDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, ProjectStatus status, ProjectPriority priority, String? startDate, String? dueDate
});




}
/// @nodoc
class _$ProjectSummaryDtoCopyWithImpl<$Res>
    implements $ProjectSummaryDtoCopyWith<$Res> {
  _$ProjectSummaryDtoCopyWithImpl(this._self, this._then);

  final ProjectSummaryDto _self;
  final $Res Function(ProjectSummaryDto) _then;

/// Create a copy of ProjectSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? priority = null,Object? startDate = freezed,Object? dueDate = freezed,}) {
  return _then(ProjectSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProjectSummaryDto].
extension ProjectSummaryDtoPatterns on ProjectSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProjectSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProjectSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProjectSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ProjectSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProjectSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProjectSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProjectSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.priority,_that.startDate,_that.dueDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate)  $default,) {final _that = this;
switch (_that) {
case _ProjectSummaryDto():
return $default(_that.id,_that.name,_that.status,_that.priority,_that.startDate,_that.dueDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate)?  $default,) {final _that = this;
switch (_that) {
case _ProjectSummaryDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.priority,_that.startDate,_that.dueDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProjectSummaryDto implements ProjectSummaryDto {
  const _ProjectSummaryDto({required this.id, required this.name, required this.status, required this.priority, this.startDate, this.dueDate});
  factory _ProjectSummaryDto.fromJson(Map<String, dynamic> json) => _$ProjectSummaryDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  ProjectStatus status;
@override final  ProjectPriority priority;
@override final  String? startDate;
@override final  String? dueDate;

/// Create a copy of ProjectSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectSummaryDtoCopyWith<_ProjectSummaryDto> get copyWith => __$ProjectSummaryDtoCopyWithImpl<_ProjectSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProjectSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,priority,startDate,dueDate);
}

@override
String toString() {
    return 'ProjectSummaryDto(id: $id, name: $name, status: $status, priority: $priority, startDate: $startDate, dueDate: $dueDate)';
}


}

/// @nodoc
abstract mixin class _$ProjectSummaryDtoCopyWith<$Res> implements $ProjectSummaryDtoCopyWith<$Res> {
  factory _$ProjectSummaryDtoCopyWith(_ProjectSummaryDto value, $Res Function(_ProjectSummaryDto) _then) = __$ProjectSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, ProjectStatus status, ProjectPriority priority, String? startDate, String? dueDate
});




}
/// @nodoc
class __$ProjectSummaryDtoCopyWithImpl<$Res>
    implements _$ProjectSummaryDtoCopyWith<$Res> {
  __$ProjectSummaryDtoCopyWithImpl(this._self, this._then);

  final _ProjectSummaryDto _self;
  final $Res Function(_ProjectSummaryDto) _then;

/// Create a copy of ProjectSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? priority = null,Object? startDate = freezed,Object? dueDate = freezed,}) {
  return _then(_ProjectSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

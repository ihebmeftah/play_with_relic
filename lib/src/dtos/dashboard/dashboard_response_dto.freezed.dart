// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DashboardTaskStatsDto {

 int get total; Map<String, int> get byStatus; int get overdue; int get dueToday; int get dueThisWeek; int get completedThisWeek;
/// Create a copy of DashboardTaskStatsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardTaskStatsDtoCopyWith<DashboardTaskStatsDto> get copyWith => _$DashboardTaskStatsDtoCopyWithImpl<DashboardTaskStatsDto>(this as DashboardTaskStatsDto, _$identity);

  /// Serializes this DashboardTaskStatsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardTaskStatsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardTaskStatsDto&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.byStatus, _this.byStatus)&&(identical(other.overdue, _this.overdue) || other.overdue == _this.overdue)&&(identical(other.dueToday, _this.dueToday) || other.dueToday == _this.dueToday)&&(identical(other.dueThisWeek, _this.dueThisWeek) || other.dueThisWeek == _this.dueThisWeek)&&(identical(other.completedThisWeek, _this.completedThisWeek) || other.completedThisWeek == _this.completedThisWeek));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardTaskStatsDto;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.byStatus),_this.overdue,_this.dueToday,_this.dueThisWeek,_this.completedThisWeek);
}

@override
String toString() {
  final _this = this as DashboardTaskStatsDto;
  return 'DashboardTaskStatsDto(total: ${_this.total}, byStatus: ${_this.byStatus}, overdue: ${_this.overdue}, dueToday: ${_this.dueToday}, dueThisWeek: ${_this.dueThisWeek}, completedThisWeek: ${_this.completedThisWeek})';
}


}

/// @nodoc
abstract mixin class $DashboardTaskStatsDtoCopyWith<$Res>  {
  factory $DashboardTaskStatsDtoCopyWith(DashboardTaskStatsDto value, $Res Function(DashboardTaskStatsDto) _then) = _$DashboardTaskStatsDtoCopyWithImpl;
@useResult
$Res call({
 int total, Map<String, int> byStatus, int overdue, int dueToday, int dueThisWeek, int completedThisWeek
});




}
/// @nodoc
class _$DashboardTaskStatsDtoCopyWithImpl<$Res>
    implements $DashboardTaskStatsDtoCopyWith<$Res> {
  _$DashboardTaskStatsDtoCopyWithImpl(this._self, this._then);

  final DashboardTaskStatsDto _self;
  final $Res Function(DashboardTaskStatsDto) _then;

/// Create a copy of DashboardTaskStatsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? byStatus = null,Object? overdue = null,Object? dueToday = null,Object? dueThisWeek = null,Object? completedThisWeek = null,}) {
  return _then(DashboardTaskStatsDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,byStatus: null == byStatus ? _self.byStatus : byStatus // ignore: cast_nullable_to_non_nullable
as Map<String, int>,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as int,dueToday: null == dueToday ? _self.dueToday : dueToday // ignore: cast_nullable_to_non_nullable
as int,dueThisWeek: null == dueThisWeek ? _self.dueThisWeek : dueThisWeek // ignore: cast_nullable_to_non_nullable
as int,completedThisWeek: null == completedThisWeek ? _self.completedThisWeek : completedThisWeek // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardTaskStatsDto].
extension DashboardTaskStatsDtoPatterns on DashboardTaskStatsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardTaskStatsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardTaskStatsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardTaskStatsDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardTaskStatsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardTaskStatsDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardTaskStatsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  Map<String, int> byStatus,  int overdue,  int dueToday,  int dueThisWeek,  int completedThisWeek)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardTaskStatsDto() when $default != null:
return $default(_that.total,_that.byStatus,_that.overdue,_that.dueToday,_that.dueThisWeek,_that.completedThisWeek);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  Map<String, int> byStatus,  int overdue,  int dueToday,  int dueThisWeek,  int completedThisWeek)  $default,) {final _that = this;
switch (_that) {
case _DashboardTaskStatsDto():
return $default(_that.total,_that.byStatus,_that.overdue,_that.dueToday,_that.dueThisWeek,_that.completedThisWeek);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  Map<String, int> byStatus,  int overdue,  int dueToday,  int dueThisWeek,  int completedThisWeek)?  $default,) {final _that = this;
switch (_that) {
case _DashboardTaskStatsDto() when $default != null:
return $default(_that.total,_that.byStatus,_that.overdue,_that.dueToday,_that.dueThisWeek,_that.completedThisWeek);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardTaskStatsDto implements DashboardTaskStatsDto {
  const _DashboardTaskStatsDto({required this.total, required  Map<String, int> byStatus, required this.overdue, required this.dueToday, required this.dueThisWeek, required this.completedThisWeek}): _byStatus = byStatus;
  factory _DashboardTaskStatsDto.fromJson(Map<String, dynamic> json) => _$DashboardTaskStatsDtoFromJson(json);

@override final  int total;
 final  Map<String, int> _byStatus;
@override Map<String, int> get byStatus {
  if (_byStatus is EqualUnmodifiableMapView) return _byStatus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_byStatus);
}

@override final  int overdue;
@override final  int dueToday;
@override final  int dueThisWeek;
@override final  int completedThisWeek;

/// Create a copy of DashboardTaskStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardTaskStatsDtoCopyWith<_DashboardTaskStatsDto> get copyWith => __$DashboardTaskStatsDtoCopyWithImpl<_DashboardTaskStatsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardTaskStatsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardTaskStatsDto&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.byStatus, _byStatus)&&(identical(other.overdue, overdue) || other.overdue == overdue)&&(identical(other.dueToday, dueToday) || other.dueToday == dueToday)&&(identical(other.dueThisWeek, dueThisWeek) || other.dueThisWeek == dueThisWeek)&&(identical(other.completedThisWeek, completedThisWeek) || other.completedThisWeek == completedThisWeek));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_byStatus),overdue,dueToday,dueThisWeek,completedThisWeek);
}

@override
String toString() {
    return 'DashboardTaskStatsDto(total: $total, byStatus: $byStatus, overdue: $overdue, dueToday: $dueToday, dueThisWeek: $dueThisWeek, completedThisWeek: $completedThisWeek)';
}


}

/// @nodoc
abstract mixin class _$DashboardTaskStatsDtoCopyWith<$Res> implements $DashboardTaskStatsDtoCopyWith<$Res> {
  factory _$DashboardTaskStatsDtoCopyWith(_DashboardTaskStatsDto value, $Res Function(_DashboardTaskStatsDto) _then) = __$DashboardTaskStatsDtoCopyWithImpl;
@override @useResult
$Res call({
 int total, Map<String, int> byStatus, int overdue, int dueToday, int dueThisWeek, int completedThisWeek
});




}
/// @nodoc
class __$DashboardTaskStatsDtoCopyWithImpl<$Res>
    implements _$DashboardTaskStatsDtoCopyWith<$Res> {
  __$DashboardTaskStatsDtoCopyWithImpl(this._self, this._then);

  final _DashboardTaskStatsDto _self;
  final $Res Function(_DashboardTaskStatsDto) _then;

/// Create a copy of DashboardTaskStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? byStatus = null,Object? overdue = null,Object? dueToday = null,Object? dueThisWeek = null,Object? completedThisWeek = null,}) {
  return _then(_DashboardTaskStatsDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,byStatus: null == byStatus ? _self._byStatus : byStatus // ignore: cast_nullable_to_non_nullable
as Map<String, int>,overdue: null == overdue ? _self.overdue : overdue // ignore: cast_nullable_to_non_nullable
as int,dueToday: null == dueToday ? _self.dueToday : dueToday // ignore: cast_nullable_to_non_nullable
as int,dueThisWeek: null == dueThisWeek ? _self.dueThisWeek : dueThisWeek // ignore: cast_nullable_to_non_nullable
as int,completedThisWeek: null == completedThisWeek ? _self.completedThisWeek : completedThisWeek // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashboardProjectStatsDto {

 int get total; Map<String, int> get byStatus;
/// Create a copy of DashboardProjectStatsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardProjectStatsDtoCopyWith<DashboardProjectStatsDto> get copyWith => _$DashboardProjectStatsDtoCopyWithImpl<DashboardProjectStatsDto>(this as DashboardProjectStatsDto, _$identity);

  /// Serializes this DashboardProjectStatsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardProjectStatsDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardProjectStatsDto&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.byStatus, _this.byStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardProjectStatsDto;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.byStatus));
}

@override
String toString() {
  final _this = this as DashboardProjectStatsDto;
  return 'DashboardProjectStatsDto(total: ${_this.total}, byStatus: ${_this.byStatus})';
}


}

/// @nodoc
abstract mixin class $DashboardProjectStatsDtoCopyWith<$Res>  {
  factory $DashboardProjectStatsDtoCopyWith(DashboardProjectStatsDto value, $Res Function(DashboardProjectStatsDto) _then) = _$DashboardProjectStatsDtoCopyWithImpl;
@useResult
$Res call({
 int total, Map<String, int> byStatus
});




}
/// @nodoc
class _$DashboardProjectStatsDtoCopyWithImpl<$Res>
    implements $DashboardProjectStatsDtoCopyWith<$Res> {
  _$DashboardProjectStatsDtoCopyWithImpl(this._self, this._then);

  final DashboardProjectStatsDto _self;
  final $Res Function(DashboardProjectStatsDto) _then;

/// Create a copy of DashboardProjectStatsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? byStatus = null,}) {
  return _then(DashboardProjectStatsDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,byStatus: null == byStatus ? _self.byStatus : byStatus // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardProjectStatsDto].
extension DashboardProjectStatsDtoPatterns on DashboardProjectStatsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardProjectStatsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardProjectStatsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardProjectStatsDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardProjectStatsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardProjectStatsDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardProjectStatsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  Map<String, int> byStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardProjectStatsDto() when $default != null:
return $default(_that.total,_that.byStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  Map<String, int> byStatus)  $default,) {final _that = this;
switch (_that) {
case _DashboardProjectStatsDto():
return $default(_that.total,_that.byStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  Map<String, int> byStatus)?  $default,) {final _that = this;
switch (_that) {
case _DashboardProjectStatsDto() when $default != null:
return $default(_that.total,_that.byStatus);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardProjectStatsDto implements DashboardProjectStatsDto {
  const _DashboardProjectStatsDto({required this.total, required  Map<String, int> byStatus}): _byStatus = byStatus;
  factory _DashboardProjectStatsDto.fromJson(Map<String, dynamic> json) => _$DashboardProjectStatsDtoFromJson(json);

@override final  int total;
 final  Map<String, int> _byStatus;
@override Map<String, int> get byStatus {
  if (_byStatus is EqualUnmodifiableMapView) return _byStatus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_byStatus);
}


/// Create a copy of DashboardProjectStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardProjectStatsDtoCopyWith<_DashboardProjectStatsDto> get copyWith => __$DashboardProjectStatsDtoCopyWithImpl<_DashboardProjectStatsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardProjectStatsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardProjectStatsDto&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.byStatus, _byStatus));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_byStatus));
}

@override
String toString() {
    return 'DashboardProjectStatsDto(total: $total, byStatus: $byStatus)';
}


}

/// @nodoc
abstract mixin class _$DashboardProjectStatsDtoCopyWith<$Res> implements $DashboardProjectStatsDtoCopyWith<$Res> {
  factory _$DashboardProjectStatsDtoCopyWith(_DashboardProjectStatsDto value, $Res Function(_DashboardProjectStatsDto) _then) = __$DashboardProjectStatsDtoCopyWithImpl;
@override @useResult
$Res call({
 int total, Map<String, int> byStatus
});




}
/// @nodoc
class __$DashboardProjectStatsDtoCopyWithImpl<$Res>
    implements _$DashboardProjectStatsDtoCopyWith<$Res> {
  __$DashboardProjectStatsDtoCopyWithImpl(this._self, this._then);

  final _DashboardProjectStatsDto _self;
  final $Res Function(_DashboardProjectStatsDto) _then;

/// Create a copy of DashboardProjectStatsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? byStatus = null,}) {
  return _then(_DashboardProjectStatsDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,byStatus: null == byStatus ? _self._byStatus : byStatus // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}


/// @nodoc
mixin _$DashboardProjectDto {

 int get id; String get name; ProjectStatus get status; ProjectPriority get priority; String? get dueDate; int get taskCount; int get doneCount;
/// Create a copy of DashboardProjectDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardProjectDtoCopyWith<DashboardProjectDto> get copyWith => _$DashboardProjectDtoCopyWithImpl<DashboardProjectDto>(this as DashboardProjectDto, _$identity);

  /// Serializes this DashboardProjectDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardProjectDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardProjectDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.taskCount, _this.taskCount) || other.taskCount == _this.taskCount)&&(identical(other.doneCount, _this.doneCount) || other.doneCount == _this.doneCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardProjectDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.status,_this.priority,_this.dueDate,_this.taskCount,_this.doneCount);
}

@override
String toString() {
  final _this = this as DashboardProjectDto;
  return 'DashboardProjectDto(id: ${_this.id}, name: ${_this.name}, status: ${_this.status}, priority: ${_this.priority}, dueDate: ${_this.dueDate}, taskCount: ${_this.taskCount}, doneCount: ${_this.doneCount})';
}


}

/// @nodoc
abstract mixin class $DashboardProjectDtoCopyWith<$Res>  {
  factory $DashboardProjectDtoCopyWith(DashboardProjectDto value, $Res Function(DashboardProjectDto) _then) = _$DashboardProjectDtoCopyWithImpl;
@useResult
$Res call({
 int id, String name, ProjectStatus status, ProjectPriority priority, String? dueDate, int taskCount, int doneCount
});




}
/// @nodoc
class _$DashboardProjectDtoCopyWithImpl<$Res>
    implements $DashboardProjectDtoCopyWith<$Res> {
  _$DashboardProjectDtoCopyWithImpl(this._self, this._then);

  final DashboardProjectDto _self;
  final $Res Function(DashboardProjectDto) _then;

/// Create a copy of DashboardProjectDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? priority = null,Object? dueDate = freezed,Object? taskCount = null,Object? doneCount = null,}) {
  return _then(DashboardProjectDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,doneCount: null == doneCount ? _self.doneCount : doneCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardProjectDto].
extension DashboardProjectDtoPatterns on DashboardProjectDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardProjectDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardProjectDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardProjectDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardProjectDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardProjectDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardProjectDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  ProjectStatus status,  ProjectPriority priority,  String? dueDate,  int taskCount,  int doneCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardProjectDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.priority,_that.dueDate,_that.taskCount,_that.doneCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  ProjectStatus status,  ProjectPriority priority,  String? dueDate,  int taskCount,  int doneCount)  $default,) {final _that = this;
switch (_that) {
case _DashboardProjectDto():
return $default(_that.id,_that.name,_that.status,_that.priority,_that.dueDate,_that.taskCount,_that.doneCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  ProjectStatus status,  ProjectPriority priority,  String? dueDate,  int taskCount,  int doneCount)?  $default,) {final _that = this;
switch (_that) {
case _DashboardProjectDto() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.priority,_that.dueDate,_that.taskCount,_that.doneCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardProjectDto implements DashboardProjectDto {
  const _DashboardProjectDto({required this.id, required this.name, required this.status, required this.priority, this.dueDate, required this.taskCount, required this.doneCount});
  factory _DashboardProjectDto.fromJson(Map<String, dynamic> json) => _$DashboardProjectDtoFromJson(json);

@override final  int id;
@override final  String name;
@override final  ProjectStatus status;
@override final  ProjectPriority priority;
@override final  String? dueDate;
@override final  int taskCount;
@override final  int doneCount;

/// Create a copy of DashboardProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardProjectDtoCopyWith<_DashboardProjectDto> get copyWith => __$DashboardProjectDtoCopyWithImpl<_DashboardProjectDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardProjectDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardProjectDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.taskCount, taskCount) || other.taskCount == taskCount)&&(identical(other.doneCount, doneCount) || other.doneCount == doneCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,status,priority,dueDate,taskCount,doneCount);
}

@override
String toString() {
    return 'DashboardProjectDto(id: $id, name: $name, status: $status, priority: $priority, dueDate: $dueDate, taskCount: $taskCount, doneCount: $doneCount)';
}


}

/// @nodoc
abstract mixin class _$DashboardProjectDtoCopyWith<$Res> implements $DashboardProjectDtoCopyWith<$Res> {
  factory _$DashboardProjectDtoCopyWith(_DashboardProjectDto value, $Res Function(_DashboardProjectDto) _then) = __$DashboardProjectDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, ProjectStatus status, ProjectPriority priority, String? dueDate, int taskCount, int doneCount
});




}
/// @nodoc
class __$DashboardProjectDtoCopyWithImpl<$Res>
    implements _$DashboardProjectDtoCopyWith<$Res> {
  __$DashboardProjectDtoCopyWithImpl(this._self, this._then);

  final _DashboardProjectDto _self;
  final $Res Function(_DashboardProjectDto) _then;

/// Create a copy of DashboardProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? priority = null,Object? dueDate = freezed,Object? taskCount = null,Object? doneCount = null,}) {
  return _then(_DashboardProjectDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,taskCount: null == taskCount ? _self.taskCount : taskCount // ignore: cast_nullable_to_non_nullable
as int,doneCount: null == doneCount ? _self.doneCount : doneCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashboardTeamDto {

 int get members; int get active; int get online;
/// Create a copy of DashboardTeamDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardTeamDtoCopyWith<DashboardTeamDto> get copyWith => _$DashboardTeamDtoCopyWithImpl<DashboardTeamDto>(this as DashboardTeamDto, _$identity);

  /// Serializes this DashboardTeamDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardTeamDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardTeamDto&&(identical(other.members, _this.members) || other.members == _this.members)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.online, _this.online) || other.online == _this.online));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardTeamDto;
  return Object.hash(runtimeType,_this.members,_this.active,_this.online);
}

@override
String toString() {
  final _this = this as DashboardTeamDto;
  return 'DashboardTeamDto(members: ${_this.members}, active: ${_this.active}, online: ${_this.online})';
}


}

/// @nodoc
abstract mixin class $DashboardTeamDtoCopyWith<$Res>  {
  factory $DashboardTeamDtoCopyWith(DashboardTeamDto value, $Res Function(DashboardTeamDto) _then) = _$DashboardTeamDtoCopyWithImpl;
@useResult
$Res call({
 int members, int active, int online
});




}
/// @nodoc
class _$DashboardTeamDtoCopyWithImpl<$Res>
    implements $DashboardTeamDtoCopyWith<$Res> {
  _$DashboardTeamDtoCopyWithImpl(this._self, this._then);

  final DashboardTeamDto _self;
  final $Res Function(DashboardTeamDto) _then;

/// Create a copy of DashboardTeamDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? members = null,Object? active = null,Object? online = null,}) {
  return _then(DashboardTeamDto(
members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as int,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DashboardTeamDto].
extension DashboardTeamDtoPatterns on DashboardTeamDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardTeamDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardTeamDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardTeamDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardTeamDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardTeamDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardTeamDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int members,  int active,  int online)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardTeamDto() when $default != null:
return $default(_that.members,_that.active,_that.online);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int members,  int active,  int online)  $default,) {final _that = this;
switch (_that) {
case _DashboardTeamDto():
return $default(_that.members,_that.active,_that.online);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int members,  int active,  int online)?  $default,) {final _that = this;
switch (_that) {
case _DashboardTeamDto() when $default != null:
return $default(_that.members,_that.active,_that.online);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DashboardTeamDto implements DashboardTeamDto {
  const _DashboardTeamDto({required this.members, required this.active, required this.online});
  factory _DashboardTeamDto.fromJson(Map<String, dynamic> json) => _$DashboardTeamDtoFromJson(json);

@override final  int members;
@override final  int active;
@override final  int online;

/// Create a copy of DashboardTeamDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardTeamDtoCopyWith<_DashboardTeamDto> get copyWith => __$DashboardTeamDtoCopyWithImpl<_DashboardTeamDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardTeamDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardTeamDto&&(identical(other.members, members) || other.members == members)&&(identical(other.active, active) || other.active == active)&&(identical(other.online, online) || other.online == online));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,members,active,online);
}

@override
String toString() {
    return 'DashboardTeamDto(members: $members, active: $active, online: $online)';
}


}

/// @nodoc
abstract mixin class _$DashboardTeamDtoCopyWith<$Res> implements $DashboardTeamDtoCopyWith<$Res> {
  factory _$DashboardTeamDtoCopyWith(_DashboardTeamDto value, $Res Function(_DashboardTeamDto) _then) = __$DashboardTeamDtoCopyWithImpl;
@override @useResult
$Res call({
 int members, int active, int online
});




}
/// @nodoc
class __$DashboardTeamDtoCopyWithImpl<$Res>
    implements _$DashboardTeamDtoCopyWith<$Res> {
  __$DashboardTeamDtoCopyWithImpl(this._self, this._then);

  final _DashboardTeamDto _self;
  final $Res Function(_DashboardTeamDto) _then;

/// Create a copy of DashboardTeamDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? members = null,Object? active = null,Object? online = null,}) {
  return _then(_DashboardTeamDto(
members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as int,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DashboardResponseDto {

 String get today; Map<String, String> get scope; DashboardTaskStatsDto get tasks; DashboardProjectStatsDto get projects; List<TaskResponseDto> get focus; List<DashboardProjectDto> get activeProjects; DashboardTeamDto? get team;
/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardResponseDtoCopyWith<DashboardResponseDto> get copyWith => _$DashboardResponseDtoCopyWithImpl<DashboardResponseDto>(this as DashboardResponseDto, _$identity);

  /// Serializes this DashboardResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DashboardResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardResponseDto&&(identical(other.today, _this.today) || other.today == _this.today)&&const DeepCollectionEquality().equals(other.scope, _this.scope)&&(identical(other.tasks, _this.tasks) || other.tasks == _this.tasks)&&(identical(other.projects, _this.projects) || other.projects == _this.projects)&&const DeepCollectionEquality().equals(other.focus, _this.focus)&&const DeepCollectionEquality().equals(other.activeProjects, _this.activeProjects)&&(identical(other.team, _this.team) || other.team == _this.team));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DashboardResponseDto;
  return Object.hash(runtimeType,_this.today,const DeepCollectionEquality().hash(_this.scope),_this.tasks,_this.projects,const DeepCollectionEquality().hash(_this.focus),const DeepCollectionEquality().hash(_this.activeProjects),_this.team);
}

@override
String toString() {
  final _this = this as DashboardResponseDto;
  return 'DashboardResponseDto(today: ${_this.today}, scope: ${_this.scope}, tasks: ${_this.tasks}, projects: ${_this.projects}, focus: ${_this.focus}, activeProjects: ${_this.activeProjects}, team: ${_this.team})';
}


}

/// @nodoc
abstract mixin class $DashboardResponseDtoCopyWith<$Res>  {
  factory $DashboardResponseDtoCopyWith(DashboardResponseDto value, $Res Function(DashboardResponseDto) _then) = _$DashboardResponseDtoCopyWithImpl;
@useResult
$Res call({
 String today, Map<String, String> scope, DashboardTaskStatsDto tasks, DashboardProjectStatsDto projects, List<TaskResponseDto> focus, List<DashboardProjectDto> activeProjects, DashboardTeamDto? team
});


$DashboardTaskStatsDtoCopyWith<$Res> get tasks;$DashboardProjectStatsDtoCopyWith<$Res> get projects;$DashboardTeamDtoCopyWith<$Res>? get team;

}
/// @nodoc
class _$DashboardResponseDtoCopyWithImpl<$Res>
    implements $DashboardResponseDtoCopyWith<$Res> {
  _$DashboardResponseDtoCopyWithImpl(this._self, this._then);

  final DashboardResponseDto _self;
  final $Res Function(DashboardResponseDto) _then;

/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? scope = null,Object? tasks = null,Object? projects = null,Object? focus = null,Object? activeProjects = null,Object? team = freezed,}) {
  return _then(DashboardResponseDto(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self.scope : scope // ignore: cast_nullable_to_non_nullable
as Map<String, String>,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as DashboardTaskStatsDto,projects: null == projects ? _self.projects : projects // ignore: cast_nullable_to_non_nullable
as DashboardProjectStatsDto,focus: null == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as List<TaskResponseDto>,activeProjects: null == activeProjects ? _self.activeProjects : activeProjects // ignore: cast_nullable_to_non_nullable
as List<DashboardProjectDto>,team: freezed == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as DashboardTeamDto?,
  ));
}
/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardTaskStatsDtoCopyWith<$Res> get tasks {
  
  return $DashboardTaskStatsDtoCopyWith<$Res>(_self.tasks, (value) {
    return _then(_self.copyWith(tasks: value));
  });
}/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardProjectStatsDtoCopyWith<$Res> get projects {
  
  return $DashboardProjectStatsDtoCopyWith<$Res>(_self.projects, (value) {
    return _then(_self.copyWith(projects: value));
  });
}/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardTeamDtoCopyWith<$Res>? get team {
    if (_self.team == null) {
    return null;
  }

  return $DashboardTeamDtoCopyWith<$Res>(_self.team!, (value) {
    return _then(_self.copyWith(team: value));
  });
}
}


/// Adds pattern-matching-related methods to [DashboardResponseDto].
extension DashboardResponseDtoPatterns on DashboardResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _DashboardResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String today,  Map<String, String> scope,  DashboardTaskStatsDto tasks,  DashboardProjectStatsDto projects,  List<TaskResponseDto> focus,  List<DashboardProjectDto> activeProjects,  DashboardTeamDto? team)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardResponseDto() when $default != null:
return $default(_that.today,_that.scope,_that.tasks,_that.projects,_that.focus,_that.activeProjects,_that.team);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String today,  Map<String, String> scope,  DashboardTaskStatsDto tasks,  DashboardProjectStatsDto projects,  List<TaskResponseDto> focus,  List<DashboardProjectDto> activeProjects,  DashboardTeamDto? team)  $default,) {final _that = this;
switch (_that) {
case _DashboardResponseDto():
return $default(_that.today,_that.scope,_that.tasks,_that.projects,_that.focus,_that.activeProjects,_that.team);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String today,  Map<String, String> scope,  DashboardTaskStatsDto tasks,  DashboardProjectStatsDto projects,  List<TaskResponseDto> focus,  List<DashboardProjectDto> activeProjects,  DashboardTeamDto? team)?  $default,) {final _that = this;
switch (_that) {
case _DashboardResponseDto() when $default != null:
return $default(_that.today,_that.scope,_that.tasks,_that.projects,_that.focus,_that.activeProjects,_that.team);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DashboardResponseDto implements DashboardResponseDto {
  const _DashboardResponseDto({required this.today, required  Map<String, String> scope, required this.tasks, required this.projects, required  List<TaskResponseDto> focus, required  List<DashboardProjectDto> activeProjects, this.team}): _scope = scope,_focus = focus,_activeProjects = activeProjects;
  factory _DashboardResponseDto.fromJson(Map<String, dynamic> json) => _$DashboardResponseDtoFromJson(json);

@override final  String today;
 final  Map<String, String> _scope;
@override Map<String, String> get scope {
  if (_scope is EqualUnmodifiableMapView) return _scope;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scope);
}

@override final  DashboardTaskStatsDto tasks;
@override final  DashboardProjectStatsDto projects;
 final  List<TaskResponseDto> _focus;
@override List<TaskResponseDto> get focus {
  if (_focus is EqualUnmodifiableListView) return _focus;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_focus);
}

 final  List<DashboardProjectDto> _activeProjects;
@override List<DashboardProjectDto> get activeProjects {
  if (_activeProjects is EqualUnmodifiableListView) return _activeProjects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activeProjects);
}

@override final  DashboardTeamDto? team;

/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardResponseDtoCopyWith<_DashboardResponseDto> get copyWith => __$DashboardResponseDtoCopyWithImpl<_DashboardResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DashboardResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardResponseDto&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.scope, _scope)&&(identical(other.tasks, tasks) || other.tasks == tasks)&&(identical(other.projects, projects) || other.projects == projects)&&const DeepCollectionEquality().equals(other.focus, _focus)&&const DeepCollectionEquality().equals(other.activeProjects, _activeProjects)&&(identical(other.team, team) || other.team == team));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,today,const DeepCollectionEquality().hash(_scope),tasks,projects,const DeepCollectionEquality().hash(_focus),const DeepCollectionEquality().hash(_activeProjects),team);
}

@override
String toString() {
    return 'DashboardResponseDto(today: $today, scope: $scope, tasks: $tasks, projects: $projects, focus: $focus, activeProjects: $activeProjects, team: $team)';
}


}

/// @nodoc
abstract mixin class _$DashboardResponseDtoCopyWith<$Res> implements $DashboardResponseDtoCopyWith<$Res> {
  factory _$DashboardResponseDtoCopyWith(_DashboardResponseDto value, $Res Function(_DashboardResponseDto) _then) = __$DashboardResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String today, Map<String, String> scope, DashboardTaskStatsDto tasks, DashboardProjectStatsDto projects, List<TaskResponseDto> focus, List<DashboardProjectDto> activeProjects, DashboardTeamDto? team
});


@override $DashboardTaskStatsDtoCopyWith<$Res> get tasks;@override $DashboardProjectStatsDtoCopyWith<$Res> get projects;@override $DashboardTeamDtoCopyWith<$Res>? get team;

}
/// @nodoc
class __$DashboardResponseDtoCopyWithImpl<$Res>
    implements _$DashboardResponseDtoCopyWith<$Res> {
  __$DashboardResponseDtoCopyWithImpl(this._self, this._then);

  final _DashboardResponseDto _self;
  final $Res Function(_DashboardResponseDto) _then;

/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = null,Object? scope = null,Object? tasks = null,Object? projects = null,Object? focus = null,Object? activeProjects = null,Object? team = freezed,}) {
  return _then(_DashboardResponseDto(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as String,scope: null == scope ? _self._scope : scope // ignore: cast_nullable_to_non_nullable
as Map<String, String>,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as DashboardTaskStatsDto,projects: null == projects ? _self.projects : projects // ignore: cast_nullable_to_non_nullable
as DashboardProjectStatsDto,focus: null == focus ? _self._focus : focus // ignore: cast_nullable_to_non_nullable
as List<TaskResponseDto>,activeProjects: null == activeProjects ? _self._activeProjects : activeProjects // ignore: cast_nullable_to_non_nullable
as List<DashboardProjectDto>,team: freezed == team ? _self.team : team // ignore: cast_nullable_to_non_nullable
as DashboardTeamDto?,
  ));
}

/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardTaskStatsDtoCopyWith<$Res> get tasks {
  
  return $DashboardTaskStatsDtoCopyWith<$Res>(_self.tasks, (value) {
    return _then(_self.copyWith(tasks: value));
  });
}/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardProjectStatsDtoCopyWith<$Res> get projects {
  
  return $DashboardProjectStatsDtoCopyWith<$Res>(_self.projects, (value) {
    return _then(_self.copyWith(projects: value));
  });
}/// Create a copy of DashboardResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DashboardTeamDtoCopyWith<$Res>? get team {
    if (_self.team == null) {
    return null;
  }

  return $DashboardTeamDtoCopyWith<$Res>(_self.team!, (value) {
    return _then(_self.copyWith(team: value));
  });
}
}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_project_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateProjectDto {

 String get name; String? get description; ProjectStatus get status; ProjectPriority get priority; String? get startDate; String? get dueDate; int? get departmentId; int? get leadId;/// The caller's staged uploads to attach.
 List<int> get attachmentIds;
/// Create a copy of CreateProjectDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateProjectDtoCopyWith<CreateProjectDto> get copyWith => _$CreateProjectDtoCopyWithImpl<CreateProjectDto>(this as CreateProjectDto, _$identity);

  /// Serializes this CreateProjectDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateProjectDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateProjectDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.departmentId, _this.departmentId) || other.departmentId == _this.departmentId)&&(identical(other.leadId, _this.leadId) || other.leadId == _this.leadId)&&const DeepCollectionEquality().equals(other.attachmentIds, _this.attachmentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateProjectDto;
  return Object.hash(runtimeType,_this.name,_this.description,_this.status,_this.priority,_this.startDate,_this.dueDate,_this.departmentId,_this.leadId,const DeepCollectionEquality().hash(_this.attachmentIds));
}

@override
String toString() {
  final _this = this as CreateProjectDto;
  return 'CreateProjectDto(name: ${_this.name}, description: ${_this.description}, status: ${_this.status}, priority: ${_this.priority}, startDate: ${_this.startDate}, dueDate: ${_this.dueDate}, departmentId: ${_this.departmentId}, leadId: ${_this.leadId}, attachmentIds: ${_this.attachmentIds})';
}


}

/// @nodoc
abstract mixin class $CreateProjectDtoCopyWith<$Res>  {
  factory $CreateProjectDtoCopyWith(CreateProjectDto value, $Res Function(CreateProjectDto) _then) = _$CreateProjectDtoCopyWithImpl;
@useResult
$Res call({
 String name, String? description, ProjectStatus status, ProjectPriority priority, String? startDate, String? dueDate, int? departmentId, int? leadId, List<int> attachmentIds
});




}
/// @nodoc
class _$CreateProjectDtoCopyWithImpl<$Res>
    implements $CreateProjectDtoCopyWith<$Res> {
  _$CreateProjectDtoCopyWithImpl(this._self, this._then);

  final CreateProjectDto _self;
  final $Res Function(CreateProjectDto) _then;

/// Create a copy of CreateProjectDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? startDate = freezed,Object? dueDate = freezed,Object? departmentId = freezed,Object? leadId = freezed,Object? attachmentIds = null,}) {
  return _then(CreateProjectDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,leadId: freezed == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as int?,attachmentIds: null == attachmentIds ? _self.attachmentIds : attachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateProjectDto].
extension CreateProjectDtoPatterns on CreateProjectDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateProjectDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateProjectDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateProjectDto value)  $default,){
final _that = this;
switch (_that) {
case _CreateProjectDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateProjectDto value)?  $default,){
final _that = this;
switch (_that) {
case _CreateProjectDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? description,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate,  int? departmentId,  int? leadId,  List<int> attachmentIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateProjectDto() when $default != null:
return $default(_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.departmentId,_that.leadId,_that.attachmentIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? description,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate,  int? departmentId,  int? leadId,  List<int> attachmentIds)  $default,) {final _that = this;
switch (_that) {
case _CreateProjectDto():
return $default(_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.departmentId,_that.leadId,_that.attachmentIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? description,  ProjectStatus status,  ProjectPriority priority,  String? startDate,  String? dueDate,  int? departmentId,  int? leadId,  List<int> attachmentIds)?  $default,) {final _that = this;
switch (_that) {
case _CreateProjectDto() when $default != null:
return $default(_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.departmentId,_that.leadId,_that.attachmentIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateProjectDto implements CreateProjectDto {
  const _CreateProjectDto({required this.name, this.description, this.status = ProjectStatus.planning, this.priority = ProjectPriority.medium, this.startDate, this.dueDate, this.departmentId, this.leadId,  List<int> attachmentIds = const <int>[]}): _attachmentIds = attachmentIds;
  factory _CreateProjectDto.fromJson(Map<String, dynamic> json) => _$CreateProjectDtoFromJson(json);

@override final  String name;
@override final  String? description;
@override@JsonKey() final  ProjectStatus status;
@override@JsonKey() final  ProjectPriority priority;
@override final  String? startDate;
@override final  String? dueDate;
@override final  int? departmentId;
@override final  int? leadId;
/// The caller's staged uploads to attach.
 final  List<int> _attachmentIds;
/// The caller's staged uploads to attach.
@override@JsonKey() List<int> get attachmentIds {
  if (_attachmentIds is EqualUnmodifiableListView) return _attachmentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachmentIds);
}


/// Create a copy of CreateProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateProjectDtoCopyWith<_CreateProjectDto> get copyWith => __$CreateProjectDtoCopyWithImpl<_CreateProjectDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateProjectDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateProjectDto&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.leadId, leadId) || other.leadId == leadId)&&const DeepCollectionEquality().equals(other.attachmentIds, _attachmentIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,description,status,priority,startDate,dueDate,departmentId,leadId,const DeepCollectionEquality().hash(_attachmentIds));
}

@override
String toString() {
    return 'CreateProjectDto(name: $name, description: $description, status: $status, priority: $priority, startDate: $startDate, dueDate: $dueDate, departmentId: $departmentId, leadId: $leadId, attachmentIds: $attachmentIds)';
}


}

/// @nodoc
abstract mixin class _$CreateProjectDtoCopyWith<$Res> implements $CreateProjectDtoCopyWith<$Res> {
  factory _$CreateProjectDtoCopyWith(_CreateProjectDto value, $Res Function(_CreateProjectDto) _then) = __$CreateProjectDtoCopyWithImpl;
@override @useResult
$Res call({
 String name, String? description, ProjectStatus status, ProjectPriority priority, String? startDate, String? dueDate, int? departmentId, int? leadId, List<int> attachmentIds
});




}
/// @nodoc
class __$CreateProjectDtoCopyWithImpl<$Res>
    implements _$CreateProjectDtoCopyWith<$Res> {
  __$CreateProjectDtoCopyWithImpl(this._self, this._then);

  final _CreateProjectDto _self;
  final $Res Function(_CreateProjectDto) _then;

/// Create a copy of CreateProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? description = freezed,Object? status = null,Object? priority = null,Object? startDate = freezed,Object? dueDate = freezed,Object? departmentId = freezed,Object? leadId = freezed,Object? attachmentIds = null,}) {
  return _then(_CreateProjectDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,leadId: freezed == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as int?,attachmentIds: null == attachmentIds ? _self._attachmentIds : attachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,
  ));
}


}

// dart format on

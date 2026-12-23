// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_project_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateProjectDto {

 String? get name; String? get description; ProjectStatus? get status; ProjectPriority? get priority; String? get startDate; String? get dueDate; int? get departmentId; int? get leadId;/// The caller's staged uploads to attach.
 List<int> get addAttachmentIds;/// Attachments of this project to delete.
 List<int> get removeAttachmentIds;/// Keys present in the body: for nullable fields, present + `null`
/// means "clear", absent means "unchanged".
@JsonKey(includeFromJson: false, includeToJson: false) Set<String> get sentKeys;
/// Create a copy of UpdateProjectDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateProjectDtoCopyWith<UpdateProjectDto> get copyWith => _$UpdateProjectDtoCopyWithImpl<UpdateProjectDto>(this as UpdateProjectDto, _$identity);

  /// Serializes this UpdateProjectDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateProjectDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateProjectDto&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.departmentId, _this.departmentId) || other.departmentId == _this.departmentId)&&(identical(other.leadId, _this.leadId) || other.leadId == _this.leadId)&&const DeepCollectionEquality().equals(other.addAttachmentIds, _this.addAttachmentIds)&&const DeepCollectionEquality().equals(other.removeAttachmentIds, _this.removeAttachmentIds)&&const DeepCollectionEquality().equals(other.sentKeys, _this.sentKeys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateProjectDto;
  return Object.hash(runtimeType,_this.name,_this.description,_this.status,_this.priority,_this.startDate,_this.dueDate,_this.departmentId,_this.leadId,const DeepCollectionEquality().hash(_this.addAttachmentIds),const DeepCollectionEquality().hash(_this.removeAttachmentIds),const DeepCollectionEquality().hash(_this.sentKeys));
}

@override
String toString() {
  final _this = this as UpdateProjectDto;
  return 'UpdateProjectDto(name: ${_this.name}, description: ${_this.description}, status: ${_this.status}, priority: ${_this.priority}, startDate: ${_this.startDate}, dueDate: ${_this.dueDate}, departmentId: ${_this.departmentId}, leadId: ${_this.leadId}, addAttachmentIds: ${_this.addAttachmentIds}, removeAttachmentIds: ${_this.removeAttachmentIds}, sentKeys: ${_this.sentKeys})';
}


}

/// @nodoc
abstract mixin class $UpdateProjectDtoCopyWith<$Res>  {
  factory $UpdateProjectDtoCopyWith(UpdateProjectDto value, $Res Function(UpdateProjectDto) _then) = _$UpdateProjectDtoCopyWithImpl;
@useResult
$Res call({
 String? name, String? description, ProjectStatus? status, ProjectPriority? priority, String? startDate, String? dueDate, int? departmentId, int? leadId, List<int> addAttachmentIds, List<int> removeAttachmentIds,@JsonKey(includeFromJson: false, includeToJson: false) Set<String> sentKeys
});




}
/// @nodoc
class _$UpdateProjectDtoCopyWithImpl<$Res>
    implements $UpdateProjectDtoCopyWith<$Res> {
  _$UpdateProjectDtoCopyWithImpl(this._self, this._then);

  final UpdateProjectDto _self;
  final $Res Function(UpdateProjectDto) _then;

/// Create a copy of UpdateProjectDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? description = freezed,Object? status = freezed,Object? priority = freezed,Object? startDate = freezed,Object? dueDate = freezed,Object? departmentId = freezed,Object? leadId = freezed,Object? addAttachmentIds = null,Object? removeAttachmentIds = null,Object? sentKeys = null,}) {
  return _then(UpdateProjectDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,leadId: freezed == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as int?,addAttachmentIds: null == addAttachmentIds ? _self.addAttachmentIds : addAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,removeAttachmentIds: null == removeAttachmentIds ? _self.removeAttachmentIds : removeAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,sentKeys: null == sentKeys ? _self.sentKeys : sentKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateProjectDto].
extension UpdateProjectDtoPatterns on UpdateProjectDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateProjectDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateProjectDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateProjectDto value)  $default,){
final _that = this;
switch (_that) {
case _UpdateProjectDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateProjectDto value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateProjectDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? description,  ProjectStatus? status,  ProjectPriority? priority,  String? startDate,  String? dueDate,  int? departmentId,  int? leadId,  List<int> addAttachmentIds,  List<int> removeAttachmentIds, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateProjectDto() when $default != null:
return $default(_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.departmentId,_that.leadId,_that.addAttachmentIds,_that.removeAttachmentIds,_that.sentKeys);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? description,  ProjectStatus? status,  ProjectPriority? priority,  String? startDate,  String? dueDate,  int? departmentId,  int? leadId,  List<int> addAttachmentIds,  List<int> removeAttachmentIds, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)  $default,) {final _that = this;
switch (_that) {
case _UpdateProjectDto():
return $default(_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.departmentId,_that.leadId,_that.addAttachmentIds,_that.removeAttachmentIds,_that.sentKeys);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? description,  ProjectStatus? status,  ProjectPriority? priority,  String? startDate,  String? dueDate,  int? departmentId,  int? leadId,  List<int> addAttachmentIds,  List<int> removeAttachmentIds, @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys)?  $default,) {final _that = this;
switch (_that) {
case _UpdateProjectDto() when $default != null:
return $default(_that.name,_that.description,_that.status,_that.priority,_that.startDate,_that.dueDate,_that.departmentId,_that.leadId,_that.addAttachmentIds,_that.removeAttachmentIds,_that.sentKeys);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateProjectDto extends UpdateProjectDto {
  const _UpdateProjectDto({this.name, this.description, this.status, this.priority, this.startDate, this.dueDate, this.departmentId, this.leadId,  List<int> addAttachmentIds = const <int>[],  List<int> removeAttachmentIds = const <int>[], @JsonKey(includeFromJson: false, includeToJson: false)  Set<String> sentKeys = const <String>{}}): _addAttachmentIds = addAttachmentIds,_removeAttachmentIds = removeAttachmentIds,_sentKeys = sentKeys,super._();
  factory _UpdateProjectDto.fromJson(Map<String, dynamic> json) => _$UpdateProjectDtoFromJson(json);

@override final  String? name;
@override final  String? description;
@override final  ProjectStatus? status;
@override final  ProjectPriority? priority;
@override final  String? startDate;
@override final  String? dueDate;
@override final  int? departmentId;
@override final  int? leadId;
/// The caller's staged uploads to attach.
 final  List<int> _addAttachmentIds;
/// The caller's staged uploads to attach.
@override@JsonKey() List<int> get addAttachmentIds {
  if (_addAttachmentIds is EqualUnmodifiableListView) return _addAttachmentIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addAttachmentIds);
}

/// Attachments of this project to delete.
 final  List<int> _removeAttachmentIds;
/// Attachments of this project to delete.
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


/// Create a copy of UpdateProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateProjectDtoCopyWith<_UpdateProjectDto> get copyWith => __$UpdateProjectDtoCopyWithImpl<_UpdateProjectDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateProjectDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateProjectDto&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.departmentId, departmentId) || other.departmentId == departmentId)&&(identical(other.leadId, leadId) || other.leadId == leadId)&&const DeepCollectionEquality().equals(other.addAttachmentIds, _addAttachmentIds)&&const DeepCollectionEquality().equals(other.removeAttachmentIds, _removeAttachmentIds)&&const DeepCollectionEquality().equals(other.sentKeys, _sentKeys));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,description,status,priority,startDate,dueDate,departmentId,leadId,const DeepCollectionEquality().hash(_addAttachmentIds),const DeepCollectionEquality().hash(_removeAttachmentIds),const DeepCollectionEquality().hash(_sentKeys));
}

@override
String toString() {
    return 'UpdateProjectDto(name: $name, description: $description, status: $status, priority: $priority, startDate: $startDate, dueDate: $dueDate, departmentId: $departmentId, leadId: $leadId, addAttachmentIds: $addAttachmentIds, removeAttachmentIds: $removeAttachmentIds, sentKeys: $sentKeys)';
}


}

/// @nodoc
abstract mixin class _$UpdateProjectDtoCopyWith<$Res> implements $UpdateProjectDtoCopyWith<$Res> {
  factory _$UpdateProjectDtoCopyWith(_UpdateProjectDto value, $Res Function(_UpdateProjectDto) _then) = __$UpdateProjectDtoCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? description, ProjectStatus? status, ProjectPriority? priority, String? startDate, String? dueDate, int? departmentId, int? leadId, List<int> addAttachmentIds, List<int> removeAttachmentIds,@JsonKey(includeFromJson: false, includeToJson: false) Set<String> sentKeys
});




}
/// @nodoc
class __$UpdateProjectDtoCopyWithImpl<$Res>
    implements _$UpdateProjectDtoCopyWith<$Res> {
  __$UpdateProjectDtoCopyWithImpl(this._self, this._then);

  final _UpdateProjectDto _self;
  final $Res Function(_UpdateProjectDto) _then;

/// Create a copy of UpdateProjectDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? description = freezed,Object? status = freezed,Object? priority = freezed,Object? startDate = freezed,Object? dueDate = freezed,Object? departmentId = freezed,Object? leadId = freezed,Object? addAttachmentIds = null,Object? removeAttachmentIds = null,Object? sentKeys = null,}) {
  return _then(_UpdateProjectDto(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ProjectStatus?,priority: freezed == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as ProjectPriority?,startDate: freezed == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as String?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as String?,departmentId: freezed == departmentId ? _self.departmentId : departmentId // ignore: cast_nullable_to_non_nullable
as int?,leadId: freezed == leadId ? _self.leadId : leadId // ignore: cast_nullable_to_non_nullable
as int?,addAttachmentIds: null == addAttachmentIds ? _self._addAttachmentIds : addAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,removeAttachmentIds: null == removeAttachmentIds ? _self._removeAttachmentIds : removeAttachmentIds // ignore: cast_nullable_to_non_nullable
as List<int>,sentKeys: null == sentKeys ? _self._sentKeys : sentKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on

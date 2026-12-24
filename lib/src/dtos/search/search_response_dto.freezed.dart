// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonHitDto {

 PersonDto get person; bool get canMessage;
/// Create a copy of PersonHitDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonHitDtoCopyWith<PersonHitDto> get copyWith => _$PersonHitDtoCopyWithImpl<PersonHitDto>(this as PersonHitDto, _$identity);

  /// Serializes this PersonHitDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PersonHitDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonHitDto&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.canMessage, _this.canMessage) || other.canMessage == _this.canMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PersonHitDto;
  return Object.hash(runtimeType,_this.person,_this.canMessage);
}

@override
String toString() {
  final _this = this as PersonHitDto;
  return 'PersonHitDto(person: ${_this.person}, canMessage: ${_this.canMessage})';
}


}

/// @nodoc
abstract mixin class $PersonHitDtoCopyWith<$Res>  {
  factory $PersonHitDtoCopyWith(PersonHitDto value, $Res Function(PersonHitDto) _then) = _$PersonHitDtoCopyWithImpl;
@useResult
$Res call({
 PersonDto person, bool canMessage
});


$PersonDtoCopyWith<$Res> get person;

}
/// @nodoc
class _$PersonHitDtoCopyWithImpl<$Res>
    implements $PersonHitDtoCopyWith<$Res> {
  _$PersonHitDtoCopyWithImpl(this._self, this._then);

  final PersonHitDto _self;
  final $Res Function(PersonHitDto) _then;

/// Create a copy of PersonHitDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? person = null,Object? canMessage = null,}) {
  return _then(PersonHitDto(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonDto,canMessage: null == canMessage ? _self.canMessage : canMessage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PersonHitDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<$Res> get person {
  
  return $PersonDtoCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// Adds pattern-matching-related methods to [PersonHitDto].
extension PersonHitDtoPatterns on PersonHitDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonHitDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonHitDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonHitDto value)  $default,){
final _that = this;
switch (_that) {
case _PersonHitDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonHitDto value)?  $default,){
final _that = this;
switch (_that) {
case _PersonHitDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PersonDto person,  bool canMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonHitDto() when $default != null:
return $default(_that.person,_that.canMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PersonDto person,  bool canMessage)  $default,) {final _that = this;
switch (_that) {
case _PersonHitDto():
return $default(_that.person,_that.canMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PersonDto person,  bool canMessage)?  $default,) {final _that = this;
switch (_that) {
case _PersonHitDto() when $default != null:
return $default(_that.person,_that.canMessage);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PersonHitDto implements PersonHitDto {
  const _PersonHitDto({required this.person, required this.canMessage});
  factory _PersonHitDto.fromJson(Map<String, dynamic> json) => _$PersonHitDtoFromJson(json);

@override final  PersonDto person;
@override final  bool canMessage;

/// Create a copy of PersonHitDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonHitDtoCopyWith<_PersonHitDto> get copyWith => __$PersonHitDtoCopyWithImpl<_PersonHitDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PersonHitDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonHitDto&&(identical(other.person, person) || other.person == person)&&(identical(other.canMessage, canMessage) || other.canMessage == canMessage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,person,canMessage);
}

@override
String toString() {
    return 'PersonHitDto(person: $person, canMessage: $canMessage)';
}


}

/// @nodoc
abstract mixin class _$PersonHitDtoCopyWith<$Res> implements $PersonHitDtoCopyWith<$Res> {
  factory _$PersonHitDtoCopyWith(_PersonHitDto value, $Res Function(_PersonHitDto) _then) = __$PersonHitDtoCopyWithImpl;
@override @useResult
$Res call({
 PersonDto person, bool canMessage
});


@override $PersonDtoCopyWith<$Res> get person;

}
/// @nodoc
class __$PersonHitDtoCopyWithImpl<$Res>
    implements _$PersonHitDtoCopyWith<$Res> {
  __$PersonHitDtoCopyWithImpl(this._self, this._then);

  final _PersonHitDto _self;
  final $Res Function(_PersonHitDto) _then;

/// Create a copy of PersonHitDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? person = null,Object? canMessage = null,}) {
  return _then(_PersonHitDto(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as PersonDto,canMessage: null == canMessage ? _self.canMessage : canMessage // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PersonHitDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonDtoCopyWith<$Res> get person {
  
  return $PersonDtoCopyWith<$Res>(_self.person, (value) {
    return _then(_self.copyWith(person: value));
  });
}
}


/// @nodoc
mixin _$SearchResponseDto {

 List<TaskResponseDto> get tasks; List<ProjectSummaryDto> get projects; List<PersonHitDto> get people; List<MeetingResponseDto> get meetings;
/// Create a copy of SearchResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchResponseDtoCopyWith<SearchResponseDto> get copyWith => _$SearchResponseDtoCopyWithImpl<SearchResponseDto>(this as SearchResponseDto, _$identity);

  /// Serializes this SearchResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SearchResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchResponseDto&&const DeepCollectionEquality().equals(other.tasks, _this.tasks)&&const DeepCollectionEquality().equals(other.projects, _this.projects)&&const DeepCollectionEquality().equals(other.people, _this.people)&&const DeepCollectionEquality().equals(other.meetings, _this.meetings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SearchResponseDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.tasks),const DeepCollectionEquality().hash(_this.projects),const DeepCollectionEquality().hash(_this.people),const DeepCollectionEquality().hash(_this.meetings));
}

@override
String toString() {
  final _this = this as SearchResponseDto;
  return 'SearchResponseDto(tasks: ${_this.tasks}, projects: ${_this.projects}, people: ${_this.people}, meetings: ${_this.meetings})';
}


}

/// @nodoc
abstract mixin class $SearchResponseDtoCopyWith<$Res>  {
  factory $SearchResponseDtoCopyWith(SearchResponseDto value, $Res Function(SearchResponseDto) _then) = _$SearchResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<TaskResponseDto> tasks, List<ProjectSummaryDto> projects, List<PersonHitDto> people, List<MeetingResponseDto> meetings
});




}
/// @nodoc
class _$SearchResponseDtoCopyWithImpl<$Res>
    implements $SearchResponseDtoCopyWith<$Res> {
  _$SearchResponseDtoCopyWithImpl(this._self, this._then);

  final SearchResponseDto _self;
  final $Res Function(SearchResponseDto) _then;

/// Create a copy of SearchResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tasks = null,Object? projects = null,Object? people = null,Object? meetings = null,}) {
  return _then(SearchResponseDto(
tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskResponseDto>,projects: null == projects ? _self.projects : projects // ignore: cast_nullable_to_non_nullable
as List<ProjectSummaryDto>,people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as List<PersonHitDto>,meetings: null == meetings ? _self.meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<MeetingResponseDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchResponseDto].
extension SearchResponseDtoPatterns on SearchResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _SearchResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _SearchResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TaskResponseDto> tasks,  List<ProjectSummaryDto> projects,  List<PersonHitDto> people,  List<MeetingResponseDto> meetings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchResponseDto() when $default != null:
return $default(_that.tasks,_that.projects,_that.people,_that.meetings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TaskResponseDto> tasks,  List<ProjectSummaryDto> projects,  List<PersonHitDto> people,  List<MeetingResponseDto> meetings)  $default,) {final _that = this;
switch (_that) {
case _SearchResponseDto():
return $default(_that.tasks,_that.projects,_that.people,_that.meetings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TaskResponseDto> tasks,  List<ProjectSummaryDto> projects,  List<PersonHitDto> people,  List<MeetingResponseDto> meetings)?  $default,) {final _that = this;
switch (_that) {
case _SearchResponseDto() when $default != null:
return $default(_that.tasks,_that.projects,_that.people,_that.meetings);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SearchResponseDto implements SearchResponseDto {
  const _SearchResponseDto({required  List<TaskResponseDto> tasks, required  List<ProjectSummaryDto> projects, required  List<PersonHitDto> people, required  List<MeetingResponseDto> meetings}): _tasks = tasks,_projects = projects,_people = people,_meetings = meetings;
  factory _SearchResponseDto.fromJson(Map<String, dynamic> json) => _$SearchResponseDtoFromJson(json);

 final  List<TaskResponseDto> _tasks;
@override List<TaskResponseDto> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}

 final  List<ProjectSummaryDto> _projects;
@override List<ProjectSummaryDto> get projects {
  if (_projects is EqualUnmodifiableListView) return _projects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_projects);
}

 final  List<PersonHitDto> _people;
@override List<PersonHitDto> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}

 final  List<MeetingResponseDto> _meetings;
@override List<MeetingResponseDto> get meetings {
  if (_meetings is EqualUnmodifiableListView) return _meetings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_meetings);
}


/// Create a copy of SearchResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchResponseDtoCopyWith<_SearchResponseDto> get copyWith => __$SearchResponseDtoCopyWithImpl<_SearchResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchResponseDto&&const DeepCollectionEquality().equals(other.tasks, _tasks)&&const DeepCollectionEquality().equals(other.projects, _projects)&&const DeepCollectionEquality().equals(other.people, _people)&&const DeepCollectionEquality().equals(other.meetings, _meetings));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_tasks),const DeepCollectionEquality().hash(_projects),const DeepCollectionEquality().hash(_people),const DeepCollectionEquality().hash(_meetings));
}

@override
String toString() {
    return 'SearchResponseDto(tasks: $tasks, projects: $projects, people: $people, meetings: $meetings)';
}


}

/// @nodoc
abstract mixin class _$SearchResponseDtoCopyWith<$Res> implements $SearchResponseDtoCopyWith<$Res> {
  factory _$SearchResponseDtoCopyWith(_SearchResponseDto value, $Res Function(_SearchResponseDto) _then) = __$SearchResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<TaskResponseDto> tasks, List<ProjectSummaryDto> projects, List<PersonHitDto> people, List<MeetingResponseDto> meetings
});




}
/// @nodoc
class __$SearchResponseDtoCopyWithImpl<$Res>
    implements _$SearchResponseDtoCopyWith<$Res> {
  __$SearchResponseDtoCopyWithImpl(this._self, this._then);

  final _SearchResponseDto _self;
  final $Res Function(_SearchResponseDto) _then;

/// Create a copy of SearchResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tasks = null,Object? projects = null,Object? people = null,Object? meetings = null,}) {
  return _then(_SearchResponseDto(
tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<TaskResponseDto>,projects: null == projects ? _self._projects : projects // ignore: cast_nullable_to_non_nullable
as List<ProjectSummaryDto>,people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<PersonHitDto>,meetings: null == meetings ? _self._meetings : meetings // ignore: cast_nullable_to_non_nullable
as List<MeetingResponseDto>,
  ));
}


}

// dart format on

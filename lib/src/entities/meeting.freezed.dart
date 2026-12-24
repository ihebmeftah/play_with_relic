// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meeting.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MeetingAttendee {

 AccountRef get account; bool get required;
/// Create a copy of MeetingAttendee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingAttendeeCopyWith<MeetingAttendee> get copyWith => _$MeetingAttendeeCopyWithImpl<MeetingAttendee>(this as MeetingAttendee, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeetingAttendee;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeetingAttendee&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.required, _this.required) || other.required == _this.required));
}


@override
int get hashCode {
  final _this = this as MeetingAttendee;
  return Object.hash(runtimeType,_this.account,_this.required);
}

@override
String toString() {
  final _this = this as MeetingAttendee;
  return 'MeetingAttendee(account: ${_this.account}, required: ${_this.required})';
}


}

/// @nodoc
abstract mixin class $MeetingAttendeeCopyWith<$Res>  {
  factory $MeetingAttendeeCopyWith(MeetingAttendee value, $Res Function(MeetingAttendee) _then) = _$MeetingAttendeeCopyWithImpl;
@useResult
$Res call({
 AccountRef account, bool required
});


$AccountRefCopyWith<$Res> get account;

}
/// @nodoc
class _$MeetingAttendeeCopyWithImpl<$Res>
    implements $MeetingAttendeeCopyWith<$Res> {
  _$MeetingAttendeeCopyWithImpl(this._self, this._then);

  final MeetingAttendee _self;
  final $Res Function(MeetingAttendee) _then;

/// Create a copy of MeetingAttendee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? account = null,Object? required = null,}) {
  return _then(MeetingAttendee(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountRef,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of MeetingAttendee
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefCopyWith<$Res> get account {
  
  return $AccountRefCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// Adds pattern-matching-related methods to [MeetingAttendee].
extension MeetingAttendeePatterns on MeetingAttendee {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeetingAttendee value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeetingAttendee() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeetingAttendee value)  $default,){
final _that = this;
switch (_that) {
case _MeetingAttendee():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeetingAttendee value)?  $default,){
final _that = this;
switch (_that) {
case _MeetingAttendee() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AccountRef account,  bool required)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeetingAttendee() when $default != null:
return $default(_that.account,_that.required);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AccountRef account,  bool required)  $default,) {final _that = this;
switch (_that) {
case _MeetingAttendee():
return $default(_that.account,_that.required);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AccountRef account,  bool required)?  $default,) {final _that = this;
switch (_that) {
case _MeetingAttendee() when $default != null:
return $default(_that.account,_that.required);case _:
  return null;

}
}

}

/// @nodoc


class _MeetingAttendee implements MeetingAttendee {
  const _MeetingAttendee({required this.account, this.required = true});
  

@override final  AccountRef account;
@override@JsonKey() final  bool required;

/// Create a copy of MeetingAttendee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeetingAttendeeCopyWith<_MeetingAttendee> get copyWith => __$MeetingAttendeeCopyWithImpl<_MeetingAttendee>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeetingAttendee&&(identical(other.account, account) || other.account == account)&&(identical(other.required, required) || other.required == required));
}


@override
int get hashCode {
    return Object.hash(runtimeType,account,required);
}

@override
String toString() {
    return 'MeetingAttendee(account: $account, required: $required)';
}


}

/// @nodoc
abstract mixin class _$MeetingAttendeeCopyWith<$Res> implements $MeetingAttendeeCopyWith<$Res> {
  factory _$MeetingAttendeeCopyWith(_MeetingAttendee value, $Res Function(_MeetingAttendee) _then) = __$MeetingAttendeeCopyWithImpl;
@override @useResult
$Res call({
 AccountRef account, bool required
});


@override $AccountRefCopyWith<$Res> get account;

}
/// @nodoc
class __$MeetingAttendeeCopyWithImpl<$Res>
    implements _$MeetingAttendeeCopyWith<$Res> {
  __$MeetingAttendeeCopyWithImpl(this._self, this._then);

  final _MeetingAttendee _self;
  final $Res Function(_MeetingAttendee) _then;

/// Create a copy of MeetingAttendee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? account = null,Object? required = null,}) {
  return _then(_MeetingAttendee(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as AccountRef,required: null == required ? _self.required : required // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of MeetingAttendee
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefCopyWith<$Res> get account {
  
  return $AccountRefCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}

/// @nodoc
mixin _$Meeting {

 int get id; String get title; String? get description;/// A room or a link.
 String? get location; DateTime get startsAt; DateTime get endsAt; int? get projectId; AccountRef? get organizer; int get adminId; List<MeetingAttendee> get attendees; DateTime get createdAt; DateTime? get updatedAt;
/// Create a copy of Meeting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeetingCopyWith<Meeting> get copyWith => _$MeetingCopyWithImpl<Meeting>(this as Meeting, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Meeting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Meeting&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.startsAt, _this.startsAt) || other.startsAt == _this.startsAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.organizer, _this.organizer) || other.organizer == _this.organizer)&&(identical(other.adminId, _this.adminId) || other.adminId == _this.adminId)&&const DeepCollectionEquality().equals(other.attendees, _this.attendees)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as Meeting;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.location,_this.startsAt,_this.endsAt,_this.projectId,_this.organizer,_this.adminId,const DeepCollectionEquality().hash(_this.attendees),_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Meeting;
  return 'Meeting(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, location: ${_this.location}, startsAt: ${_this.startsAt}, endsAt: ${_this.endsAt}, projectId: ${_this.projectId}, organizer: ${_this.organizer}, adminId: ${_this.adminId}, attendees: ${_this.attendees}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $MeetingCopyWith<$Res>  {
  factory $MeetingCopyWith(Meeting value, $Res Function(Meeting) _then) = _$MeetingCopyWithImpl;
@useResult
$Res call({
 int id, String title, String? description, String? location, DateTime startsAt, DateTime endsAt, int? projectId, AccountRef? organizer, int adminId, List<MeetingAttendee> attendees, DateTime createdAt, DateTime? updatedAt
});


$AccountRefCopyWith<$Res>? get organizer;

}
/// @nodoc
class _$MeetingCopyWithImpl<$Res>
    implements $MeetingCopyWith<$Res> {
  _$MeetingCopyWithImpl(this._self, this._then);

  final Meeting _self;
  final $Res Function(Meeting) _then;

/// Create a copy of Meeting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? location = freezed,Object? startsAt = null,Object? endsAt = null,Object? projectId = freezed,Object? organizer = freezed,Object? adminId = null,Object? attendees = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(Meeting(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,organizer: freezed == organizer ? _self.organizer : organizer // ignore: cast_nullable_to_non_nullable
as AccountRef?,adminId: null == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as int,attendees: null == attendees ? _self.attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<MeetingAttendee>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Meeting
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefCopyWith<$Res>? get organizer {
    if (_self.organizer == null) {
    return null;
  }

  return $AccountRefCopyWith<$Res>(_self.organizer!, (value) {
    return _then(_self.copyWith(organizer: value));
  });
}
}


/// Adds pattern-matching-related methods to [Meeting].
extension MeetingPatterns on Meeting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Meeting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Meeting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Meeting value)  $default,){
final _that = this;
switch (_that) {
case _Meeting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Meeting value)?  $default,){
final _that = this;
switch (_that) {
case _Meeting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String? description,  String? location,  DateTime startsAt,  DateTime endsAt,  int? projectId,  AccountRef? organizer,  int adminId,  List<MeetingAttendee> attendees,  DateTime createdAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Meeting() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.organizer,_that.adminId,_that.attendees,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String? description,  String? location,  DateTime startsAt,  DateTime endsAt,  int? projectId,  AccountRef? organizer,  int adminId,  List<MeetingAttendee> attendees,  DateTime createdAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Meeting():
return $default(_that.id,_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.organizer,_that.adminId,_that.attendees,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String? description,  String? location,  DateTime startsAt,  DateTime endsAt,  int? projectId,  AccountRef? organizer,  int adminId,  List<MeetingAttendee> attendees,  DateTime createdAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Meeting() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.location,_that.startsAt,_that.endsAt,_that.projectId,_that.organizer,_that.adminId,_that.attendees,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _Meeting implements Meeting {
  const _Meeting({required this.id, required this.title, this.description, this.location, required this.startsAt, required this.endsAt, this.projectId, this.organizer, required this.adminId,  List<MeetingAttendee> attendees = const <MeetingAttendee>[], required this.createdAt, this.updatedAt}): _attendees = attendees;
  

@override final  int id;
@override final  String title;
@override final  String? description;
/// A room or a link.
@override final  String? location;
@override final  DateTime startsAt;
@override final  DateTime endsAt;
@override final  int? projectId;
@override final  AccountRef? organizer;
@override final  int adminId;
 final  List<MeetingAttendee> _attendees;
@override@JsonKey() List<MeetingAttendee> get attendees {
  if (_attendees is EqualUnmodifiableListView) return _attendees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendees);
}

@override final  DateTime createdAt;
@override final  DateTime? updatedAt;

/// Create a copy of Meeting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeetingCopyWith<_Meeting> get copyWith => __$MeetingCopyWithImpl<_Meeting>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Meeting&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.startsAt, startsAt) || other.startsAt == startsAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.organizer, organizer) || other.organizer == organizer)&&(identical(other.adminId, adminId) || other.adminId == adminId)&&const DeepCollectionEquality().equals(other.attendees, _attendees)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,location,startsAt,endsAt,projectId,organizer,adminId,const DeepCollectionEquality().hash(_attendees),createdAt,updatedAt);
}

@override
String toString() {
    return 'Meeting(id: $id, title: $title, description: $description, location: $location, startsAt: $startsAt, endsAt: $endsAt, projectId: $projectId, organizer: $organizer, adminId: $adminId, attendees: $attendees, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$MeetingCopyWith<$Res> implements $MeetingCopyWith<$Res> {
  factory _$MeetingCopyWith(_Meeting value, $Res Function(_Meeting) _then) = __$MeetingCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String? description, String? location, DateTime startsAt, DateTime endsAt, int? projectId, AccountRef? organizer, int adminId, List<MeetingAttendee> attendees, DateTime createdAt, DateTime? updatedAt
});


@override $AccountRefCopyWith<$Res>? get organizer;

}
/// @nodoc
class __$MeetingCopyWithImpl<$Res>
    implements _$MeetingCopyWith<$Res> {
  __$MeetingCopyWithImpl(this._self, this._then);

  final _Meeting _self;
  final $Res Function(_Meeting) _then;

/// Create a copy of Meeting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? location = freezed,Object? startsAt = null,Object? endsAt = null,Object? projectId = freezed,Object? organizer = freezed,Object? adminId = null,Object? attendees = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_Meeting(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,startsAt: null == startsAt ? _self.startsAt : startsAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,organizer: freezed == organizer ? _self.organizer : organizer // ignore: cast_nullable_to_non_nullable
as AccountRef?,adminId: null == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as int,attendees: null == attendees ? _self._attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<MeetingAttendee>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Meeting
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefCopyWith<$Res>? get organizer {
    if (_self.organizer == null) {
    return null;
  }

  return $AccountRefCopyWith<$Res>(_self.organizer!, (value) {
    return _then(_self.copyWith(organizer: value));
  });
}
}

// dart format on

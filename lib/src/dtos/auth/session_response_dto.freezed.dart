// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeviceDto {

/// "Chrome on macOS".
 String get label; String? get browser; String? get os; DeviceType get type;
/// Create a copy of DeviceDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceDtoCopyWith<DeviceDto> get copyWith => _$DeviceDtoCopyWithImpl<DeviceDto>(this as DeviceDto, _$identity);

  /// Serializes this DeviceDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeviceDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceDto&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.browser, _this.browser) || other.browser == _this.browser)&&(identical(other.os, _this.os) || other.os == _this.os)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeviceDto;
  return Object.hash(runtimeType,_this.label,_this.browser,_this.os,_this.type);
}

@override
String toString() {
  final _this = this as DeviceDto;
  return 'DeviceDto(label: ${_this.label}, browser: ${_this.browser}, os: ${_this.os}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $DeviceDtoCopyWith<$Res>  {
  factory $DeviceDtoCopyWith(DeviceDto value, $Res Function(DeviceDto) _then) = _$DeviceDtoCopyWithImpl;
@useResult
$Res call({
 String label, String? browser, String? os, DeviceType type
});




}
/// @nodoc
class _$DeviceDtoCopyWithImpl<$Res>
    implements $DeviceDtoCopyWith<$Res> {
  _$DeviceDtoCopyWithImpl(this._self, this._then);

  final DeviceDto _self;
  final $Res Function(DeviceDto) _then;

/// Create a copy of DeviceDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? browser = freezed,Object? os = freezed,Object? type = null,}) {
  return _then(DeviceDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,browser: freezed == browser ? _self.browser : browser // ignore: cast_nullable_to_non_nullable
as String?,os: freezed == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DeviceType,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceDto].
extension DeviceDtoPatterns on DeviceDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceDto value)  $default,){
final _that = this;
switch (_that) {
case _DeviceDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceDto value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String? browser,  String? os,  DeviceType type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceDto() when $default != null:
return $default(_that.label,_that.browser,_that.os,_that.type);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String? browser,  String? os,  DeviceType type)  $default,) {final _that = this;
switch (_that) {
case _DeviceDto():
return $default(_that.label,_that.browser,_that.os,_that.type);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String? browser,  String? os,  DeviceType type)?  $default,) {final _that = this;
switch (_that) {
case _DeviceDto() when $default != null:
return $default(_that.label,_that.browser,_that.os,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeviceDto implements DeviceDto {
  const _DeviceDto({required this.label, this.browser, this.os, required this.type});
  factory _DeviceDto.fromJson(Map<String, dynamic> json) => _$DeviceDtoFromJson(json);

/// "Chrome on macOS".
@override final  String label;
@override final  String? browser;
@override final  String? os;
@override final  DeviceType type;

/// Create a copy of DeviceDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceDtoCopyWith<_DeviceDto> get copyWith => __$DeviceDtoCopyWithImpl<_DeviceDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeviceDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceDto&&(identical(other.label, label) || other.label == label)&&(identical(other.browser, browser) || other.browser == browser)&&(identical(other.os, os) || other.os == os)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,browser,os,type);
}

@override
String toString() {
    return 'DeviceDto(label: $label, browser: $browser, os: $os, type: $type)';
}


}

/// @nodoc
abstract mixin class _$DeviceDtoCopyWith<$Res> implements $DeviceDtoCopyWith<$Res> {
  factory _$DeviceDtoCopyWith(_DeviceDto value, $Res Function(_DeviceDto) _then) = __$DeviceDtoCopyWithImpl;
@override @useResult
$Res call({
 String label, String? browser, String? os, DeviceType type
});




}
/// @nodoc
class __$DeviceDtoCopyWithImpl<$Res>
    implements _$DeviceDtoCopyWith<$Res> {
  __$DeviceDtoCopyWithImpl(this._self, this._then);

  final _DeviceDto _self;
  final $Res Function(_DeviceDto) _then;

/// Create a copy of DeviceDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? browser = freezed,Object? os = freezed,Object? type = null,}) {
  return _then(_DeviceDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,browser: freezed == browser ? _self.browser : browser // ignore: cast_nullable_to_non_nullable
as String?,os: freezed == os ? _self.os : os // ignore: cast_nullable_to_non_nullable
as String?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DeviceType,
  ));
}


}


/// @nodoc
mixin _$SessionResponseDto {

 int get id;/// The session making this request.
 bool get current;/// Has the realtime socket open right now.
 bool get online; DeviceDto get device; String? get ipAddress;/// "Paris, France", "Local network", or `null` when unknown.
 String? get location; DateTime get createdAt; DateTime get lastActiveAt;
/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionResponseDtoCopyWith<SessionResponseDto> get copyWith => _$SessionResponseDtoCopyWithImpl<SessionResponseDto>(this as SessionResponseDto, _$identity);

  /// Serializes this SessionResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SessionResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.device, _this.device) || other.device == _this.device)&&(identical(other.ipAddress, _this.ipAddress) || other.ipAddress == _this.ipAddress)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.lastActiveAt, _this.lastActiveAt) || other.lastActiveAt == _this.lastActiveAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SessionResponseDto;
  return Object.hash(runtimeType,_this.id,_this.current,_this.online,_this.device,_this.ipAddress,_this.location,_this.createdAt,_this.lastActiveAt);
}

@override
String toString() {
  final _this = this as SessionResponseDto;
  return 'SessionResponseDto(id: ${_this.id}, current: ${_this.current}, online: ${_this.online}, device: ${_this.device}, ipAddress: ${_this.ipAddress}, location: ${_this.location}, createdAt: ${_this.createdAt}, lastActiveAt: ${_this.lastActiveAt})';
}


}

/// @nodoc
abstract mixin class $SessionResponseDtoCopyWith<$Res>  {
  factory $SessionResponseDtoCopyWith(SessionResponseDto value, $Res Function(SessionResponseDto) _then) = _$SessionResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, bool current, bool online, DeviceDto device, String? ipAddress, String? location, DateTime createdAt, DateTime lastActiveAt
});


$DeviceDtoCopyWith<$Res> get device;

}
/// @nodoc
class _$SessionResponseDtoCopyWithImpl<$Res>
    implements $SessionResponseDtoCopyWith<$Res> {
  _$SessionResponseDtoCopyWithImpl(this._self, this._then);

  final SessionResponseDto _self;
  final $Res Function(SessionResponseDto) _then;

/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? current = null,Object? online = null,Object? device = null,Object? ipAddress = freezed,Object? location = freezed,Object? createdAt = null,Object? lastActiveAt = null,}) {
  return _then(SessionResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as bool,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as DeviceDto,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastActiveAt: null == lastActiveAt ? _self.lastActiveAt : lastActiveAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceDtoCopyWith<$Res> get device {
  
  return $DeviceDtoCopyWith<$Res>(_self.device, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}


/// Adds pattern-matching-related methods to [SessionResponseDto].
extension SessionResponseDtoPatterns on SessionResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _SessionResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  bool current,  bool online,  DeviceDto device,  String? ipAddress,  String? location,  DateTime createdAt,  DateTime lastActiveAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
return $default(_that.id,_that.current,_that.online,_that.device,_that.ipAddress,_that.location,_that.createdAt,_that.lastActiveAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  bool current,  bool online,  DeviceDto device,  String? ipAddress,  String? location,  DateTime createdAt,  DateTime lastActiveAt)  $default,) {final _that = this;
switch (_that) {
case _SessionResponseDto():
return $default(_that.id,_that.current,_that.online,_that.device,_that.ipAddress,_that.location,_that.createdAt,_that.lastActiveAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  bool current,  bool online,  DeviceDto device,  String? ipAddress,  String? location,  DateTime createdAt,  DateTime lastActiveAt)?  $default,) {final _that = this;
switch (_that) {
case _SessionResponseDto() when $default != null:
return $default(_that.id,_that.current,_that.online,_that.device,_that.ipAddress,_that.location,_that.createdAt,_that.lastActiveAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _SessionResponseDto implements SessionResponseDto {
  const _SessionResponseDto({required this.id, required this.current, required this.online, required this.device, this.ipAddress, this.location, required this.createdAt, required this.lastActiveAt});
  factory _SessionResponseDto.fromJson(Map<String, dynamic> json) => _$SessionResponseDtoFromJson(json);

@override final  int id;
/// The session making this request.
@override final  bool current;
/// Has the realtime socket open right now.
@override final  bool online;
@override final  DeviceDto device;
@override final  String? ipAddress;
/// "Paris, France", "Local network", or `null` when unknown.
@override final  String? location;
@override final  DateTime createdAt;
@override final  DateTime lastActiveAt;

/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionResponseDtoCopyWith<_SessionResponseDto> get copyWith => __$SessionResponseDtoCopyWithImpl<_SessionResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SessionResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.current, current) || other.current == current)&&(identical(other.online, online) || other.online == online)&&(identical(other.device, device) || other.device == device)&&(identical(other.ipAddress, ipAddress) || other.ipAddress == ipAddress)&&(identical(other.location, location) || other.location == location)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastActiveAt, lastActiveAt) || other.lastActiveAt == lastActiveAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,current,online,device,ipAddress,location,createdAt,lastActiveAt);
}

@override
String toString() {
    return 'SessionResponseDto(id: $id, current: $current, online: $online, device: $device, ipAddress: $ipAddress, location: $location, createdAt: $createdAt, lastActiveAt: $lastActiveAt)';
}


}

/// @nodoc
abstract mixin class _$SessionResponseDtoCopyWith<$Res> implements $SessionResponseDtoCopyWith<$Res> {
  factory _$SessionResponseDtoCopyWith(_SessionResponseDto value, $Res Function(_SessionResponseDto) _then) = __$SessionResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, bool current, bool online, DeviceDto device, String? ipAddress, String? location, DateTime createdAt, DateTime lastActiveAt
});


@override $DeviceDtoCopyWith<$Res> get device;

}
/// @nodoc
class __$SessionResponseDtoCopyWithImpl<$Res>
    implements _$SessionResponseDtoCopyWith<$Res> {
  __$SessionResponseDtoCopyWithImpl(this._self, this._then);

  final _SessionResponseDto _self;
  final $Res Function(_SessionResponseDto) _then;

/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? current = null,Object? online = null,Object? device = null,Object? ipAddress = freezed,Object? location = freezed,Object? createdAt = null,Object? lastActiveAt = null,}) {
  return _then(_SessionResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as bool,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,device: null == device ? _self.device : device // ignore: cast_nullable_to_non_nullable
as DeviceDto,ipAddress: freezed == ipAddress ? _self.ipAddress : ipAddress // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastActiveAt: null == lastActiveAt ? _self.lastActiveAt : lastActiveAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of SessionResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceDtoCopyWith<$Res> get device {
  
  return $DeviceDtoCopyWith<$Res>(_self.device, (value) {
    return _then(_self.copyWith(device: value));
  });
}
}

// dart format on

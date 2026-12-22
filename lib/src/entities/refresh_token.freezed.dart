// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refresh_token.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RefreshToken {

 int get id; Role get role; int get accountId;/// The sign-in this token belongs to.
 int get sessionId; DateTime get expiresAt; DateTime? get revokedAt;
/// Create a copy of RefreshToken
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefreshTokenCopyWith<RefreshToken> get copyWith => _$RefreshTokenCopyWithImpl<RefreshToken>(this as RefreshToken, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RefreshToken;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefreshToken&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.accountId, _this.accountId) || other.accountId == _this.accountId)&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.revokedAt, _this.revokedAt) || other.revokedAt == _this.revokedAt));
}


@override
int get hashCode {
  final _this = this as RefreshToken;
  return Object.hash(runtimeType,_this.id,_this.role,_this.accountId,_this.sessionId,_this.expiresAt,_this.revokedAt);
}

@override
String toString() {
  final _this = this as RefreshToken;
  return 'RefreshToken(id: ${_this.id}, role: ${_this.role}, accountId: ${_this.accountId}, sessionId: ${_this.sessionId}, expiresAt: ${_this.expiresAt}, revokedAt: ${_this.revokedAt})';
}


}

/// @nodoc
abstract mixin class $RefreshTokenCopyWith<$Res>  {
  factory $RefreshTokenCopyWith(RefreshToken value, $Res Function(RefreshToken) _then) = _$RefreshTokenCopyWithImpl;
@useResult
$Res call({
 int id, Role role, int accountId, int sessionId, DateTime expiresAt, DateTime? revokedAt
});




}
/// @nodoc
class _$RefreshTokenCopyWithImpl<$Res>
    implements $RefreshTokenCopyWith<$Res> {
  _$RefreshTokenCopyWithImpl(this._self, this._then);

  final RefreshToken _self;
  final $Res Function(RefreshToken) _then;

/// Create a copy of RefreshToken
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? role = null,Object? accountId = null,Object? sessionId = null,Object? expiresAt = null,Object? revokedAt = freezed,}) {
  return _then(RefreshToken(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RefreshToken].
extension RefreshTokenPatterns on RefreshToken {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefreshToken value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefreshToken() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefreshToken value)  $default,){
final _that = this;
switch (_that) {
case _RefreshToken():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefreshToken value)?  $default,){
final _that = this;
switch (_that) {
case _RefreshToken() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  Role role,  int accountId,  int sessionId,  DateTime expiresAt,  DateTime? revokedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefreshToken() when $default != null:
return $default(_that.id,_that.role,_that.accountId,_that.sessionId,_that.expiresAt,_that.revokedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  Role role,  int accountId,  int sessionId,  DateTime expiresAt,  DateTime? revokedAt)  $default,) {final _that = this;
switch (_that) {
case _RefreshToken():
return $default(_that.id,_that.role,_that.accountId,_that.sessionId,_that.expiresAt,_that.revokedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  Role role,  int accountId,  int sessionId,  DateTime expiresAt,  DateTime? revokedAt)?  $default,) {final _that = this;
switch (_that) {
case _RefreshToken() when $default != null:
return $default(_that.id,_that.role,_that.accountId,_that.sessionId,_that.expiresAt,_that.revokedAt);case _:
  return null;

}
}

}

/// @nodoc


class _RefreshToken extends RefreshToken {
  const _RefreshToken({required this.id, required this.role, required this.accountId, required this.sessionId, required this.expiresAt, this.revokedAt}): super._();
  

@override final  int id;
@override final  Role role;
@override final  int accountId;
/// The sign-in this token belongs to.
@override final  int sessionId;
@override final  DateTime expiresAt;
@override final  DateTime? revokedAt;

/// Create a copy of RefreshToken
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefreshTokenCopyWith<_RefreshToken> get copyWith => __$RefreshTokenCopyWithImpl<_RefreshToken>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefreshToken&&(identical(other.id, id) || other.id == id)&&(identical(other.role, role) || other.role == role)&&(identical(other.accountId, accountId) || other.accountId == accountId)&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,role,accountId,sessionId,expiresAt,revokedAt);
}

@override
String toString() {
    return 'RefreshToken(id: $id, role: $role, accountId: $accountId, sessionId: $sessionId, expiresAt: $expiresAt, revokedAt: $revokedAt)';
}


}

/// @nodoc
abstract mixin class _$RefreshTokenCopyWith<$Res> implements $RefreshTokenCopyWith<$Res> {
  factory _$RefreshTokenCopyWith(_RefreshToken value, $Res Function(_RefreshToken) _then) = __$RefreshTokenCopyWithImpl;
@override @useResult
$Res call({
 int id, Role role, int accountId, int sessionId, DateTime expiresAt, DateTime? revokedAt
});




}
/// @nodoc
class __$RefreshTokenCopyWithImpl<$Res>
    implements _$RefreshTokenCopyWith<$Res> {
  __$RefreshTokenCopyWithImpl(this._self, this._then);

  final _RefreshToken _self;
  final $Res Function(_RefreshToken) _then;

/// Create a copy of RefreshToken
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? role = null,Object? accountId = null,Object? sessionId = null,Object? expiresAt = null,Object? revokedAt = freezed,}) {
  return _then(_RefreshToken(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,accountId: null == accountId ? _self.accountId : accountId // ignore: cast_nullable_to_non_nullable
as int,sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

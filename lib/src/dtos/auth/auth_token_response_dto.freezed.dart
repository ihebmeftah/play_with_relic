// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_token_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthTokenResponseDto {

 String get accessToken; String get tokenType;/// Seconds until [accessToken] expires.
 int get expiresIn;/// Single-use: `POST /auth/refresh` swaps it for a new pair.
 String get refreshToken;/// Seconds until [refreshToken] expires.
 int get refreshExpiresIn;/// The signed-in admin or user (JSON key kept as `user`).
 AccountResponseDto get user;
/// Create a copy of AuthTokenResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthTokenResponseDtoCopyWith<AuthTokenResponseDto> get copyWith => _$AuthTokenResponseDtoCopyWithImpl<AuthTokenResponseDto>(this as AuthTokenResponseDto, _$identity);

  /// Serializes this AuthTokenResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthTokenResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthTokenResponseDto&&(identical(other.accessToken, _this.accessToken) || other.accessToken == _this.accessToken)&&(identical(other.tokenType, _this.tokenType) || other.tokenType == _this.tokenType)&&(identical(other.expiresIn, _this.expiresIn) || other.expiresIn == _this.expiresIn)&&(identical(other.refreshToken, _this.refreshToken) || other.refreshToken == _this.refreshToken)&&(identical(other.refreshExpiresIn, _this.refreshExpiresIn) || other.refreshExpiresIn == _this.refreshExpiresIn)&&(identical(other.user, _this.user) || other.user == _this.user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthTokenResponseDto;
  return Object.hash(runtimeType,_this.accessToken,_this.tokenType,_this.expiresIn,_this.refreshToken,_this.refreshExpiresIn,_this.user);
}

@override
String toString() {
  final _this = this as AuthTokenResponseDto;
  return 'AuthTokenResponseDto(accessToken: ${_this.accessToken}, tokenType: ${_this.tokenType}, expiresIn: ${_this.expiresIn}, refreshToken: ${_this.refreshToken}, refreshExpiresIn: ${_this.refreshExpiresIn}, user: ${_this.user})';
}


}

/// @nodoc
abstract mixin class $AuthTokenResponseDtoCopyWith<$Res>  {
  factory $AuthTokenResponseDtoCopyWith(AuthTokenResponseDto value, $Res Function(AuthTokenResponseDto) _then) = _$AuthTokenResponseDtoCopyWithImpl;
@useResult
$Res call({
 String accessToken, String tokenType, int expiresIn, String refreshToken, int refreshExpiresIn, AccountResponseDto user
});


$AccountResponseDtoCopyWith<$Res> get user;

}
/// @nodoc
class _$AuthTokenResponseDtoCopyWithImpl<$Res>
    implements $AuthTokenResponseDtoCopyWith<$Res> {
  _$AuthTokenResponseDtoCopyWithImpl(this._self, this._then);

  final AuthTokenResponseDto _self;
  final $Res Function(AuthTokenResponseDto) _then;

/// Create a copy of AuthTokenResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accessToken = null,Object? tokenType = null,Object? expiresIn = null,Object? refreshToken = null,Object? refreshExpiresIn = null,Object? user = null,}) {
  return _then(AuthTokenResponseDto(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,refreshExpiresIn: null == refreshExpiresIn ? _self.refreshExpiresIn : refreshExpiresIn // ignore: cast_nullable_to_non_nullable
as int,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AccountResponseDto,
  ));
}
/// Create a copy of AuthTokenResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountResponseDtoCopyWith<$Res> get user {
  
  return $AccountResponseDtoCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthTokenResponseDto].
extension AuthTokenResponseDtoPatterns on AuthTokenResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthTokenResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthTokenResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthTokenResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AuthTokenResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthTokenResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AuthTokenResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String accessToken,  String tokenType,  int expiresIn,  String refreshToken,  int refreshExpiresIn,  AccountResponseDto user)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthTokenResponseDto() when $default != null:
return $default(_that.accessToken,_that.tokenType,_that.expiresIn,_that.refreshToken,_that.refreshExpiresIn,_that.user);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String accessToken,  String tokenType,  int expiresIn,  String refreshToken,  int refreshExpiresIn,  AccountResponseDto user)  $default,) {final _that = this;
switch (_that) {
case _AuthTokenResponseDto():
return $default(_that.accessToken,_that.tokenType,_that.expiresIn,_that.refreshToken,_that.refreshExpiresIn,_that.user);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String accessToken,  String tokenType,  int expiresIn,  String refreshToken,  int refreshExpiresIn,  AccountResponseDto user)?  $default,) {final _that = this;
switch (_that) {
case _AuthTokenResponseDto() when $default != null:
return $default(_that.accessToken,_that.tokenType,_that.expiresIn,_that.refreshToken,_that.refreshExpiresIn,_that.user);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _AuthTokenResponseDto implements AuthTokenResponseDto {
  const _AuthTokenResponseDto({required this.accessToken, this.tokenType = 'Bearer', required this.expiresIn, required this.refreshToken, required this.refreshExpiresIn, required this.user});
  factory _AuthTokenResponseDto.fromJson(Map<String, dynamic> json) => _$AuthTokenResponseDtoFromJson(json);

@override final  String accessToken;
@override@JsonKey() final  String tokenType;
/// Seconds until [accessToken] expires.
@override final  int expiresIn;
/// Single-use: `POST /auth/refresh` swaps it for a new pair.
@override final  String refreshToken;
/// Seconds until [refreshToken] expires.
@override final  int refreshExpiresIn;
/// The signed-in admin or user (JSON key kept as `user`).
@override final  AccountResponseDto user;

/// Create a copy of AuthTokenResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthTokenResponseDtoCopyWith<_AuthTokenResponseDto> get copyWith => __$AuthTokenResponseDtoCopyWithImpl<_AuthTokenResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthTokenResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthTokenResponseDto&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.tokenType, tokenType) || other.tokenType == tokenType)&&(identical(other.expiresIn, expiresIn) || other.expiresIn == expiresIn)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.refreshExpiresIn, refreshExpiresIn) || other.refreshExpiresIn == refreshExpiresIn)&&(identical(other.user, user) || other.user == user));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accessToken,tokenType,expiresIn,refreshToken,refreshExpiresIn,user);
}

@override
String toString() {
    return 'AuthTokenResponseDto(accessToken: $accessToken, tokenType: $tokenType, expiresIn: $expiresIn, refreshToken: $refreshToken, refreshExpiresIn: $refreshExpiresIn, user: $user)';
}


}

/// @nodoc
abstract mixin class _$AuthTokenResponseDtoCopyWith<$Res> implements $AuthTokenResponseDtoCopyWith<$Res> {
  factory _$AuthTokenResponseDtoCopyWith(_AuthTokenResponseDto value, $Res Function(_AuthTokenResponseDto) _then) = __$AuthTokenResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String accessToken, String tokenType, int expiresIn, String refreshToken, int refreshExpiresIn, AccountResponseDto user
});


@override $AccountResponseDtoCopyWith<$Res> get user;

}
/// @nodoc
class __$AuthTokenResponseDtoCopyWithImpl<$Res>
    implements _$AuthTokenResponseDtoCopyWith<$Res> {
  __$AuthTokenResponseDtoCopyWithImpl(this._self, this._then);

  final _AuthTokenResponseDto _self;
  final $Res Function(_AuthTokenResponseDto) _then;

/// Create a copy of AuthTokenResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accessToken = null,Object? tokenType = null,Object? expiresIn = null,Object? refreshToken = null,Object? refreshExpiresIn = null,Object? user = null,}) {
  return _then(_AuthTokenResponseDto(
accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,tokenType: null == tokenType ? _self.tokenType : tokenType // ignore: cast_nullable_to_non_nullable
as String,expiresIn: null == expiresIn ? _self.expiresIn : expiresIn // ignore: cast_nullable_to_non_nullable
as int,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,refreshExpiresIn: null == refreshExpiresIn ? _self.refreshExpiresIn : refreshExpiresIn // ignore: cast_nullable_to_non_nullable
as int,user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as AccountResponseDto,
  ));
}

/// Create a copy of AuthTokenResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountResponseDtoCopyWith<$Res> get user {
  
  return $AccountResponseDtoCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on

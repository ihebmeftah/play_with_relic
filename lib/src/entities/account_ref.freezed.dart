// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_ref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountRef {

 Role get role; int get id;
/// Create a copy of AccountRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountRefCopyWith<AccountRef> get copyWith => _$AccountRefCopyWithImpl<AccountRef>(this as AccountRef, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountRef&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as AccountRef;
  return Object.hash(runtimeType,_this.role,_this.id);
}

@override
String toString() {
  final _this = this as AccountRef;
  return 'AccountRef(role: ${_this.role}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $AccountRefCopyWith<$Res>  {
  factory $AccountRefCopyWith(AccountRef value, $Res Function(AccountRef) _then) = _$AccountRefCopyWithImpl;
@useResult
$Res call({
 Role role, int id
});




}
/// @nodoc
class _$AccountRefCopyWithImpl<$Res>
    implements $AccountRefCopyWith<$Res> {
  _$AccountRefCopyWithImpl(this._self, this._then);

  final AccountRef _self;
  final $Res Function(AccountRef) _then;

/// Create a copy of AccountRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? id = null,}) {
  return _then(AccountRef(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountRef].
extension AccountRefPatterns on AccountRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountRef value)  $default,){
final _that = this;
switch (_that) {
case _AccountRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountRef value)?  $default,){
final _that = this;
switch (_that) {
case _AccountRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Role role,  int id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountRef() when $default != null:
return $default(_that.role,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Role role,  int id)  $default,) {final _that = this;
switch (_that) {
case _AccountRef():
return $default(_that.role,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Role role,  int id)?  $default,) {final _that = this;
switch (_that) {
case _AccountRef() when $default != null:
return $default(_that.role,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _AccountRef extends AccountRef {
  const _AccountRef({required this.role, required this.id}): super._();
  

@override final  Role role;
@override final  int id;

/// Create a copy of AccountRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountRefCopyWith<_AccountRef> get copyWith => __$AccountRefCopyWithImpl<_AccountRef>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountRef&&(identical(other.role, role) || other.role == role)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,role,id);
}

@override
String toString() {
    return 'AccountRef(role: $role, id: $id)';
}


}

/// @nodoc
abstract mixin class _$AccountRefCopyWith<$Res> implements $AccountRefCopyWith<$Res> {
  factory _$AccountRefCopyWith(_AccountRef value, $Res Function(_AccountRef) _then) = __$AccountRefCopyWithImpl;
@override @useResult
$Res call({
 Role role, int id
});




}
/// @nodoc
class __$AccountRefCopyWithImpl<$Res>
    implements _$AccountRefCopyWith<$Res> {
  __$AccountRefCopyWithImpl(this._self, this._then);

  final _AccountRef _self;
  final $Res Function(_AccountRef) _then;

/// Create a copy of AccountRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? id = null,}) {
  return _then(_AccountRef(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Admin {

 int get id; String get name; String get email; DateTime get createdAt; DateTime? get updatedAt;/// Profile photo file name in the avatar storage. `null` = none.
 String? get avatar;
/// Create a copy of Admin
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminCopyWith<Admin> get copyWith => _$AdminCopyWithImpl<Admin>(this as Admin, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Admin;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Admin&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}


@override
int get hashCode {
  final _this = this as Admin;
  return Object.hash(runtimeType,_this.id,_this.name,_this.email,_this.createdAt,_this.updatedAt,_this.avatar);
}

@override
String toString() {
  final _this = this as Admin;
  return 'Admin(id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $AdminCopyWith<$Res>  {
  factory $AdminCopyWith(Admin value, $Res Function(Admin) _then) = _$AdminCopyWithImpl;
@useResult
$Res call({
 int id, String name, String email, DateTime createdAt, DateTime? updatedAt, String? avatar
});




}
/// @nodoc
class _$AdminCopyWithImpl<$Res>
    implements $AdminCopyWith<$Res> {
  _$AdminCopyWithImpl(this._self, this._then);

  final Admin _self;
  final $Res Function(Admin) _then;

/// Create a copy of Admin
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? email = null,Object? createdAt = null,Object? updatedAt = freezed,Object? avatar = freezed,}) {
  return _then(Admin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Admin].
extension AdminPatterns on Admin {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Admin value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Admin() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Admin value)  $default,){
final _that = this;
switch (_that) {
case _Admin():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Admin value)?  $default,){
final _that = this;
switch (_that) {
case _Admin() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String email,  DateTime createdAt,  DateTime? updatedAt,  String? avatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Admin() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.createdAt,_that.updatedAt,_that.avatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String email,  DateTime createdAt,  DateTime? updatedAt,  String? avatar)  $default,) {final _that = this;
switch (_that) {
case _Admin():
return $default(_that.id,_that.name,_that.email,_that.createdAt,_that.updatedAt,_that.avatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String email,  DateTime createdAt,  DateTime? updatedAt,  String? avatar)?  $default,) {final _that = this;
switch (_that) {
case _Admin() when $default != null:
return $default(_that.id,_that.name,_that.email,_that.createdAt,_that.updatedAt,_that.avatar);case _:
  return null;

}
}

}

/// @nodoc


class _Admin implements Admin {
  const _Admin({required this.id, required this.name, required this.email, required this.createdAt, this.updatedAt, this.avatar});
  

@override final  int id;
@override final  String name;
@override final  String email;
@override final  DateTime createdAt;
@override final  DateTime? updatedAt;
/// Profile photo file name in the avatar storage. `null` = none.
@override final  String? avatar;

/// Create a copy of Admin
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminCopyWith<_Admin> get copyWith => __$AdminCopyWithImpl<_Admin>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Admin&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,email,createdAt,updatedAt,avatar);
}

@override
String toString() {
    return 'Admin(id: $id, name: $name, email: $email, createdAt: $createdAt, updatedAt: $updatedAt, avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$AdminCopyWith<$Res> implements $AdminCopyWith<$Res> {
  factory _$AdminCopyWith(_Admin value, $Res Function(_Admin) _then) = __$AdminCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String email, DateTime createdAt, DateTime? updatedAt, String? avatar
});




}
/// @nodoc
class __$AdminCopyWithImpl<$Res>
    implements _$AdminCopyWith<$Res> {
  __$AdminCopyWithImpl(this._self, this._then);

  final _Admin _self;
  final $Res Function(_Admin) _then;

/// Create a copy of Admin
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? email = null,Object? createdAt = null,Object? updatedAt = freezed,Object? avatar = freezed,}) {
  return _then(_Admin(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

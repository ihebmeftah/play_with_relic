// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attachment_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AttachmentResponseDto {

 int get id; AttachmentKind get kind; String get fileName; String get contentType; int get size; int? get durationMs; String? get url; DateTime get createdAt;
/// Create a copy of AttachmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttachmentResponseDtoCopyWith<AttachmentResponseDto> get copyWith => _$AttachmentResponseDtoCopyWithImpl<AttachmentResponseDto>(this as AttachmentResponseDto, _$identity);

  /// Serializes this AttachmentResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AttachmentResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AttachmentResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.durationMs, _this.durationMs) || other.durationMs == _this.durationMs)&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AttachmentResponseDto;
  return Object.hash(runtimeType,_this.id,_this.kind,_this.fileName,_this.contentType,_this.size,_this.durationMs,_this.url,_this.createdAt);
}

@override
String toString() {
  final _this = this as AttachmentResponseDto;
  return 'AttachmentResponseDto(id: ${_this.id}, kind: ${_this.kind}, fileName: ${_this.fileName}, contentType: ${_this.contentType}, size: ${_this.size}, durationMs: ${_this.durationMs}, url: ${_this.url}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AttachmentResponseDtoCopyWith<$Res>  {
  factory $AttachmentResponseDtoCopyWith(AttachmentResponseDto value, $Res Function(AttachmentResponseDto) _then) = _$AttachmentResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, AttachmentKind kind, String fileName, String contentType, int size, int? durationMs, String? url, DateTime createdAt
});




}
/// @nodoc
class _$AttachmentResponseDtoCopyWithImpl<$Res>
    implements $AttachmentResponseDtoCopyWith<$Res> {
  _$AttachmentResponseDtoCopyWithImpl(this._self, this._then);

  final AttachmentResponseDto _self;
  final $Res Function(AttachmentResponseDto) _then;

/// Create a copy of AttachmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? fileName = null,Object? contentType = null,Object? size = null,Object? durationMs = freezed,Object? url = freezed,Object? createdAt = null,}) {
  return _then(AttachmentResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AttachmentKind,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [AttachmentResponseDto].
extension AttachmentResponseDtoPatterns on AttachmentResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AttachmentResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AttachmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AttachmentResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _AttachmentResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AttachmentResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _AttachmentResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  AttachmentKind kind,  String fileName,  String contentType,  int size,  int? durationMs,  String? url,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AttachmentResponseDto() when $default != null:
return $default(_that.id,_that.kind,_that.fileName,_that.contentType,_that.size,_that.durationMs,_that.url,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  AttachmentKind kind,  String fileName,  String contentType,  int size,  int? durationMs,  String? url,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _AttachmentResponseDto():
return $default(_that.id,_that.kind,_that.fileName,_that.contentType,_that.size,_that.durationMs,_that.url,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  AttachmentKind kind,  String fileName,  String contentType,  int size,  int? durationMs,  String? url,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AttachmentResponseDto() when $default != null:
return $default(_that.id,_that.kind,_that.fileName,_that.contentType,_that.size,_that.durationMs,_that.url,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AttachmentResponseDto implements AttachmentResponseDto {
  const _AttachmentResponseDto({required this.id, required this.kind, required this.fileName, required this.contentType, required this.size, this.durationMs, this.url, required this.createdAt});
  factory _AttachmentResponseDto.fromJson(Map<String, dynamic> json) => _$AttachmentResponseDtoFromJson(json);

@override final  int id;
@override final  AttachmentKind kind;
@override final  String fileName;
@override final  String contentType;
@override final  int size;
@override final  int? durationMs;
@override final  String? url;
@override final  DateTime createdAt;

/// Create a copy of AttachmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttachmentResponseDtoCopyWith<_AttachmentResponseDto> get copyWith => __$AttachmentResponseDtoCopyWithImpl<_AttachmentResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AttachmentResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AttachmentResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.size, size) || other.size == size)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.url, url) || other.url == url)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,fileName,contentType,size,durationMs,url,createdAt);
}

@override
String toString() {
    return 'AttachmentResponseDto(id: $id, kind: $kind, fileName: $fileName, contentType: $contentType, size: $size, durationMs: $durationMs, url: $url, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AttachmentResponseDtoCopyWith<$Res> implements $AttachmentResponseDtoCopyWith<$Res> {
  factory _$AttachmentResponseDtoCopyWith(_AttachmentResponseDto value, $Res Function(_AttachmentResponseDto) _then) = __$AttachmentResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, AttachmentKind kind, String fileName, String contentType, int size, int? durationMs, String? url, DateTime createdAt
});




}
/// @nodoc
class __$AttachmentResponseDtoCopyWithImpl<$Res>
    implements _$AttachmentResponseDtoCopyWith<$Res> {
  __$AttachmentResponseDtoCopyWithImpl(this._self, this._then);

  final _AttachmentResponseDto _self;
  final $Res Function(_AttachmentResponseDto) _then;

/// Create a copy of AttachmentResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? fileName = null,Object? contentType = null,Object? size = null,Object? durationMs = freezed,Object? url = freezed,Object? createdAt = null,}) {
  return _then(_AttachmentResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AttachmentKind,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'attachment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Attachment {

 int get id;/// The workspace (owning admin).
 int get adminId;/// Who uploaded it; `null` once that account is deleted.
 AccountRef? get uploader; int? get projectId; int? get taskId; int? get messageId; AttachmentKind get kind; String get fileName; String get contentType;/// Bytes.
 int get size;/// Voice recordings: length measured by the client, if it sent one.
 int? get durationMs;/// Its name in the attachment storage (never sent to clients).
 String get storageKey; DateTime get createdAt;
/// Create a copy of Attachment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AttachmentCopyWith<Attachment> get copyWith => _$AttachmentCopyWithImpl<Attachment>(this as Attachment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Attachment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Attachment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.adminId, _this.adminId) || other.adminId == _this.adminId)&&(identical(other.uploader, _this.uploader) || other.uploader == _this.uploader)&&(identical(other.projectId, _this.projectId) || other.projectId == _this.projectId)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.messageId, _this.messageId) || other.messageId == _this.messageId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.contentType, _this.contentType) || other.contentType == _this.contentType)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.durationMs, _this.durationMs) || other.durationMs == _this.durationMs)&&(identical(other.storageKey, _this.storageKey) || other.storageKey == _this.storageKey)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as Attachment;
  return Object.hash(runtimeType,_this.id,_this.adminId,_this.uploader,_this.projectId,_this.taskId,_this.messageId,_this.kind,_this.fileName,_this.contentType,_this.size,_this.durationMs,_this.storageKey,_this.createdAt);
}

@override
String toString() {
  final _this = this as Attachment;
  return 'Attachment(id: ${_this.id}, adminId: ${_this.adminId}, uploader: ${_this.uploader}, projectId: ${_this.projectId}, taskId: ${_this.taskId}, messageId: ${_this.messageId}, kind: ${_this.kind}, fileName: ${_this.fileName}, contentType: ${_this.contentType}, size: ${_this.size}, durationMs: ${_this.durationMs}, storageKey: ${_this.storageKey}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AttachmentCopyWith<$Res>  {
  factory $AttachmentCopyWith(Attachment value, $Res Function(Attachment) _then) = _$AttachmentCopyWithImpl;
@useResult
$Res call({
 int id, int adminId, AccountRef? uploader, int? projectId, int? taskId, int? messageId, AttachmentKind kind, String fileName, String contentType, int size, int? durationMs, String storageKey, DateTime createdAt
});


$AccountRefCopyWith<$Res>? get uploader;

}
/// @nodoc
class _$AttachmentCopyWithImpl<$Res>
    implements $AttachmentCopyWith<$Res> {
  _$AttachmentCopyWithImpl(this._self, this._then);

  final Attachment _self;
  final $Res Function(Attachment) _then;

/// Create a copy of Attachment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? adminId = null,Object? uploader = freezed,Object? projectId = freezed,Object? taskId = freezed,Object? messageId = freezed,Object? kind = null,Object? fileName = null,Object? contentType = null,Object? size = null,Object? durationMs = freezed,Object? storageKey = null,Object? createdAt = null,}) {
  return _then(Attachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,adminId: null == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as int,uploader: freezed == uploader ? _self.uploader : uploader // ignore: cast_nullable_to_non_nullable
as AccountRef?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int?,messageId: freezed == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as int?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AttachmentKind,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,storageKey: null == storageKey ? _self.storageKey : storageKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Attachment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefCopyWith<$Res>? get uploader {
    if (_self.uploader == null) {
    return null;
  }

  return $AccountRefCopyWith<$Res>(_self.uploader!, (value) {
    return _then(_self.copyWith(uploader: value));
  });
}
}


/// Adds pattern-matching-related methods to [Attachment].
extension AttachmentPatterns on Attachment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Attachment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Attachment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Attachment value)  $default,){
final _that = this;
switch (_that) {
case _Attachment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Attachment value)?  $default,){
final _that = this;
switch (_that) {
case _Attachment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int adminId,  AccountRef? uploader,  int? projectId,  int? taskId,  int? messageId,  AttachmentKind kind,  String fileName,  String contentType,  int size,  int? durationMs,  String storageKey,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Attachment() when $default != null:
return $default(_that.id,_that.adminId,_that.uploader,_that.projectId,_that.taskId,_that.messageId,_that.kind,_that.fileName,_that.contentType,_that.size,_that.durationMs,_that.storageKey,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int adminId,  AccountRef? uploader,  int? projectId,  int? taskId,  int? messageId,  AttachmentKind kind,  String fileName,  String contentType,  int size,  int? durationMs,  String storageKey,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _Attachment():
return $default(_that.id,_that.adminId,_that.uploader,_that.projectId,_that.taskId,_that.messageId,_that.kind,_that.fileName,_that.contentType,_that.size,_that.durationMs,_that.storageKey,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int adminId,  AccountRef? uploader,  int? projectId,  int? taskId,  int? messageId,  AttachmentKind kind,  String fileName,  String contentType,  int size,  int? durationMs,  String storageKey,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Attachment() when $default != null:
return $default(_that.id,_that.adminId,_that.uploader,_that.projectId,_that.taskId,_that.messageId,_that.kind,_that.fileName,_that.contentType,_that.size,_that.durationMs,_that.storageKey,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _Attachment extends Attachment {
  const _Attachment({required this.id, required this.adminId, this.uploader, this.projectId, this.taskId, this.messageId, required this.kind, required this.fileName, required this.contentType, required this.size, this.durationMs, required this.storageKey, required this.createdAt}): super._();
  

@override final  int id;
/// The workspace (owning admin).
@override final  int adminId;
/// Who uploaded it; `null` once that account is deleted.
@override final  AccountRef? uploader;
@override final  int? projectId;
@override final  int? taskId;
@override final  int? messageId;
@override final  AttachmentKind kind;
@override final  String fileName;
@override final  String contentType;
/// Bytes.
@override final  int size;
/// Voice recordings: length measured by the client, if it sent one.
@override final  int? durationMs;
/// Its name in the attachment storage (never sent to clients).
@override final  String storageKey;
@override final  DateTime createdAt;

/// Create a copy of Attachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AttachmentCopyWith<_Attachment> get copyWith => __$AttachmentCopyWithImpl<_Attachment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Attachment&&(identical(other.id, id) || other.id == id)&&(identical(other.adminId, adminId) || other.adminId == adminId)&&(identical(other.uploader, uploader) || other.uploader == uploader)&&(identical(other.projectId, projectId) || other.projectId == projectId)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.contentType, contentType) || other.contentType == contentType)&&(identical(other.size, size) || other.size == size)&&(identical(other.durationMs, durationMs) || other.durationMs == durationMs)&&(identical(other.storageKey, storageKey) || other.storageKey == storageKey)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,adminId,uploader,projectId,taskId,messageId,kind,fileName,contentType,size,durationMs,storageKey,createdAt);
}

@override
String toString() {
    return 'Attachment(id: $id, adminId: $adminId, uploader: $uploader, projectId: $projectId, taskId: $taskId, messageId: $messageId, kind: $kind, fileName: $fileName, contentType: $contentType, size: $size, durationMs: $durationMs, storageKey: $storageKey, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AttachmentCopyWith<$Res> implements $AttachmentCopyWith<$Res> {
  factory _$AttachmentCopyWith(_Attachment value, $Res Function(_Attachment) _then) = __$AttachmentCopyWithImpl;
@override @useResult
$Res call({
 int id, int adminId, AccountRef? uploader, int? projectId, int? taskId, int? messageId, AttachmentKind kind, String fileName, String contentType, int size, int? durationMs, String storageKey, DateTime createdAt
});


@override $AccountRefCopyWith<$Res>? get uploader;

}
/// @nodoc
class __$AttachmentCopyWithImpl<$Res>
    implements _$AttachmentCopyWith<$Res> {
  __$AttachmentCopyWithImpl(this._self, this._then);

  final _Attachment _self;
  final $Res Function(_Attachment) _then;

/// Create a copy of Attachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? adminId = null,Object? uploader = freezed,Object? projectId = freezed,Object? taskId = freezed,Object? messageId = freezed,Object? kind = null,Object? fileName = null,Object? contentType = null,Object? size = null,Object? durationMs = freezed,Object? storageKey = null,Object? createdAt = null,}) {
  return _then(_Attachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,adminId: null == adminId ? _self.adminId : adminId // ignore: cast_nullable_to_non_nullable
as int,uploader: freezed == uploader ? _self.uploader : uploader // ignore: cast_nullable_to_non_nullable
as AccountRef?,projectId: freezed == projectId ? _self.projectId : projectId // ignore: cast_nullable_to_non_nullable
as int?,taskId: freezed == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as int?,messageId: freezed == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as int?,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AttachmentKind,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,contentType: null == contentType ? _self.contentType : contentType // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,durationMs: freezed == durationMs ? _self.durationMs : durationMs // ignore: cast_nullable_to_non_nullable
as int?,storageKey: null == storageKey ? _self.storageKey : storageKey // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Attachment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefCopyWith<$Res>? get uploader {
    if (_self.uploader == null) {
    return null;
  }

  return $AccountRefCopyWith<$Res>(_self.uploader!, (value) {
    return _then(_self.copyWith(uploader: value));
  });
}
}

// dart format on

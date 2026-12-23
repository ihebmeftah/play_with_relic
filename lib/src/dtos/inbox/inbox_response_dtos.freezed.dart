// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inbox_response_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AccountRefDto {

 Role get role; int get id;
/// Create a copy of AccountRefDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountRefDtoCopyWith<AccountRefDto> get copyWith => _$AccountRefDtoCopyWithImpl<AccountRefDto>(this as AccountRefDto, _$identity);

  /// Serializes this AccountRefDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AccountRefDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountRefDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.id, _this.id) || other.id == _this.id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AccountRefDto;
  return Object.hash(runtimeType,_this.role,_this.id);
}

@override
String toString() {
  final _this = this as AccountRefDto;
  return 'AccountRefDto(role: ${_this.role}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $AccountRefDtoCopyWith<$Res>  {
  factory $AccountRefDtoCopyWith(AccountRefDto value, $Res Function(AccountRefDto) _then) = _$AccountRefDtoCopyWithImpl;
@useResult
$Res call({
 Role role, int id
});




}
/// @nodoc
class _$AccountRefDtoCopyWithImpl<$Res>
    implements $AccountRefDtoCopyWith<$Res> {
  _$AccountRefDtoCopyWithImpl(this._self, this._then);

  final AccountRefDto _self;
  final $Res Function(AccountRefDto) _then;

/// Create a copy of AccountRefDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? id = null,}) {
  return _then(AccountRefDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountRefDto].
extension AccountRefDtoPatterns on AccountRefDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountRefDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountRefDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountRefDto value)  $default,){
final _that = this;
switch (_that) {
case _AccountRefDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountRefDto value)?  $default,){
final _that = this;
switch (_that) {
case _AccountRefDto() when $default != null:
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
case _AccountRefDto() when $default != null:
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
case _AccountRefDto():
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
case _AccountRefDto() when $default != null:
return $default(_that.role,_that.id);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AccountRefDto implements AccountRefDto {
  const _AccountRefDto({required this.role, required this.id});
  factory _AccountRefDto.fromJson(Map<String, dynamic> json) => _$AccountRefDtoFromJson(json);

@override final  Role role;
@override final  int id;

/// Create a copy of AccountRefDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountRefDtoCopyWith<_AccountRefDto> get copyWith => __$AccountRefDtoCopyWithImpl<_AccountRefDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AccountRefDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountRefDto&&(identical(other.role, role) || other.role == role)&&(identical(other.id, id) || other.id == id));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,id);
}

@override
String toString() {
    return 'AccountRefDto(role: $role, id: $id)';
}


}

/// @nodoc
abstract mixin class _$AccountRefDtoCopyWith<$Res> implements $AccountRefDtoCopyWith<$Res> {
  factory _$AccountRefDtoCopyWith(_AccountRefDto value, $Res Function(_AccountRefDto) _then) = __$AccountRefDtoCopyWithImpl;
@override @useResult
$Res call({
 Role role, int id
});




}
/// @nodoc
class __$AccountRefDtoCopyWithImpl<$Res>
    implements _$AccountRefDtoCopyWith<$Res> {
  __$AccountRefDtoCopyWithImpl(this._self, this._then);

  final _AccountRefDto _self;
  final $Res Function(_AccountRefDto) _then;

/// Create a copy of AccountRefDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? id = null,}) {
  return _then(_AccountRefDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$MessageResponseDto {

 int get id; AccountRefDto get sender; AccountRefDto get recipient; String get body; DateTime get createdAt; DateTime? get readAt; DateTime? get deletedAt; List<AttachmentResponseDto> get attachments;
/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessageResponseDtoCopyWith<MessageResponseDto> get copyWith => _$MessageResponseDtoCopyWithImpl<MessageResponseDto>(this as MessageResponseDto, _$identity);

  /// Serializes this MessageResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MessageResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessageResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sender, _this.sender) || other.sender == _this.sender)&&(identical(other.recipient, _this.recipient) || other.recipient == _this.recipient)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MessageResponseDto;
  return Object.hash(runtimeType,_this.id,_this.sender,_this.recipient,_this.body,_this.createdAt,_this.readAt,_this.deletedAt,const DeepCollectionEquality().hash(_this.attachments));
}

@override
String toString() {
  final _this = this as MessageResponseDto;
  return 'MessageResponseDto(id: ${_this.id}, sender: ${_this.sender}, recipient: ${_this.recipient}, body: ${_this.body}, createdAt: ${_this.createdAt}, readAt: ${_this.readAt}, deletedAt: ${_this.deletedAt}, attachments: ${_this.attachments})';
}


}

/// @nodoc
abstract mixin class $MessageResponseDtoCopyWith<$Res>  {
  factory $MessageResponseDtoCopyWith(MessageResponseDto value, $Res Function(MessageResponseDto) _then) = _$MessageResponseDtoCopyWithImpl;
@useResult
$Res call({
 int id, AccountRefDto sender, AccountRefDto recipient, String body, DateTime createdAt, DateTime? readAt, DateTime? deletedAt, List<AttachmentResponseDto> attachments
});


$AccountRefDtoCopyWith<$Res> get sender;$AccountRefDtoCopyWith<$Res> get recipient;

}
/// @nodoc
class _$MessageResponseDtoCopyWithImpl<$Res>
    implements $MessageResponseDtoCopyWith<$Res> {
  _$MessageResponseDtoCopyWithImpl(this._self, this._then);

  final MessageResponseDto _self;
  final $Res Function(MessageResponseDto) _then;

/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sender = null,Object? recipient = null,Object? body = null,Object? createdAt = null,Object? readAt = freezed,Object? deletedAt = freezed,Object? attachments = null,}) {
  return _then(MessageResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,sender: null == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as AccountRefDto,recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as AccountRefDto,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<AttachmentResponseDto>,
  ));
}
/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefDtoCopyWith<$Res> get sender {
  
  return $AccountRefDtoCopyWith<$Res>(_self.sender, (value) {
    return _then(_self.copyWith(sender: value));
  });
}/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefDtoCopyWith<$Res> get recipient {
  
  return $AccountRefDtoCopyWith<$Res>(_self.recipient, (value) {
    return _then(_self.copyWith(recipient: value));
  });
}
}


/// Adds pattern-matching-related methods to [MessageResponseDto].
extension MessageResponseDtoPatterns on MessageResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MessageResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MessageResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MessageResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _MessageResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MessageResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _MessageResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  AccountRefDto sender,  AccountRefDto recipient,  String body,  DateTime createdAt,  DateTime? readAt,  DateTime? deletedAt,  List<AttachmentResponseDto> attachments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MessageResponseDto() when $default != null:
return $default(_that.id,_that.sender,_that.recipient,_that.body,_that.createdAt,_that.readAt,_that.deletedAt,_that.attachments);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  AccountRefDto sender,  AccountRefDto recipient,  String body,  DateTime createdAt,  DateTime? readAt,  DateTime? deletedAt,  List<AttachmentResponseDto> attachments)  $default,) {final _that = this;
switch (_that) {
case _MessageResponseDto():
return $default(_that.id,_that.sender,_that.recipient,_that.body,_that.createdAt,_that.readAt,_that.deletedAt,_that.attachments);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  AccountRefDto sender,  AccountRefDto recipient,  String body,  DateTime createdAt,  DateTime? readAt,  DateTime? deletedAt,  List<AttachmentResponseDto> attachments)?  $default,) {final _that = this;
switch (_that) {
case _MessageResponseDto() when $default != null:
return $default(_that.id,_that.sender,_that.recipient,_that.body,_that.createdAt,_that.readAt,_that.deletedAt,_that.attachments);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _MessageResponseDto implements MessageResponseDto {
  const _MessageResponseDto({required this.id, required this.sender, required this.recipient, required this.body, required this.createdAt, this.readAt, this.deletedAt,  List<AttachmentResponseDto> attachments = const <AttachmentResponseDto>[]}): _attachments = attachments;
  factory _MessageResponseDto.fromJson(Map<String, dynamic> json) => _$MessageResponseDtoFromJson(json);

@override final  int id;
@override final  AccountRefDto sender;
@override final  AccountRefDto recipient;
@override final  String body;
@override final  DateTime createdAt;
@override final  DateTime? readAt;
@override final  DateTime? deletedAt;
 final  List<AttachmentResponseDto> _attachments;
@override@JsonKey() List<AttachmentResponseDto> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}


/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MessageResponseDtoCopyWith<_MessageResponseDto> get copyWith => __$MessageResponseDtoCopyWithImpl<_MessageResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MessageResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MessageResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.sender, sender) || other.sender == sender)&&(identical(other.recipient, recipient) || other.recipient == recipient)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.readAt, readAt) || other.readAt == readAt)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&const DeepCollectionEquality().equals(other.attachments, _attachments));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,sender,recipient,body,createdAt,readAt,deletedAt,const DeepCollectionEquality().hash(_attachments));
}

@override
String toString() {
    return 'MessageResponseDto(id: $id, sender: $sender, recipient: $recipient, body: $body, createdAt: $createdAt, readAt: $readAt, deletedAt: $deletedAt, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class _$MessageResponseDtoCopyWith<$Res> implements $MessageResponseDtoCopyWith<$Res> {
  factory _$MessageResponseDtoCopyWith(_MessageResponseDto value, $Res Function(_MessageResponseDto) _then) = __$MessageResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int id, AccountRefDto sender, AccountRefDto recipient, String body, DateTime createdAt, DateTime? readAt, DateTime? deletedAt, List<AttachmentResponseDto> attachments
});


@override $AccountRefDtoCopyWith<$Res> get sender;@override $AccountRefDtoCopyWith<$Res> get recipient;

}
/// @nodoc
class __$MessageResponseDtoCopyWithImpl<$Res>
    implements _$MessageResponseDtoCopyWith<$Res> {
  __$MessageResponseDtoCopyWithImpl(this._self, this._then);

  final _MessageResponseDto _self;
  final $Res Function(_MessageResponseDto) _then;

/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sender = null,Object? recipient = null,Object? body = null,Object? createdAt = null,Object? readAt = freezed,Object? deletedAt = freezed,Object? attachments = null,}) {
  return _then(_MessageResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,sender: null == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as AccountRefDto,recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as AccountRefDto,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,attachments: null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<AttachmentResponseDto>,
  ));
}

/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefDtoCopyWith<$Res> get sender {
  
  return $AccountRefDtoCopyWith<$Res>(_self.sender, (value) {
    return _then(_self.copyWith(sender: value));
  });
}/// Create a copy of MessageResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AccountRefDtoCopyWith<$Res> get recipient {
  
  return $AccountRefDtoCopyWith<$Res>(_self.recipient, (value) {
    return _then(_self.copyWith(recipient: value));
  });
}
}


/// @nodoc
mixin _$ContactDto {

 Role get role; int get id; String get name; String get email; bool get online; DateTime? get lastSeenAt; bool get isActive; bool get canMessage;/// Profile photo, relative to the API base (`/api/v1/avatars/...`).
 String? get avatarUrl;
/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContactDtoCopyWith<ContactDto> get copyWith => _$ContactDtoCopyWithImpl<ContactDto>(this as ContactDto, _$identity);

  /// Serializes this ContactDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContactDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContactDto&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.canMessage, _this.canMessage) || other.canMessage == _this.canMessage)&&(identical(other.avatarUrl, _this.avatarUrl) || other.avatarUrl == _this.avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContactDto;
  return Object.hash(runtimeType,_this.role,_this.id,_this.name,_this.email,_this.online,_this.lastSeenAt,_this.isActive,_this.canMessage,_this.avatarUrl);
}

@override
String toString() {
  final _this = this as ContactDto;
  return 'ContactDto(role: ${_this.role}, id: ${_this.id}, name: ${_this.name}, email: ${_this.email}, online: ${_this.online}, lastSeenAt: ${_this.lastSeenAt}, isActive: ${_this.isActive}, canMessage: ${_this.canMessage}, avatarUrl: ${_this.avatarUrl})';
}


}

/// @nodoc
abstract mixin class $ContactDtoCopyWith<$Res>  {
  factory $ContactDtoCopyWith(ContactDto value, $Res Function(ContactDto) _then) = _$ContactDtoCopyWithImpl;
@useResult
$Res call({
 Role role, int id, String name, String email, bool online, DateTime? lastSeenAt, bool isActive, bool canMessage, String? avatarUrl
});




}
/// @nodoc
class _$ContactDtoCopyWithImpl<$Res>
    implements $ContactDtoCopyWith<$Res> {
  _$ContactDtoCopyWithImpl(this._self, this._then);

  final ContactDto _self;
  final $Res Function(ContactDto) _then;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? id = null,Object? name = null,Object? email = null,Object? online = null,Object? lastSeenAt = freezed,Object? isActive = null,Object? canMessage = null,Object? avatarUrl = freezed,}) {
  return _then(ContactDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,canMessage: null == canMessage ? _self.canMessage : canMessage // ignore: cast_nullable_to_non_nullable
as bool,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContactDto].
extension ContactDtoPatterns on ContactDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContactDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContactDto value)  $default,){
final _that = this;
switch (_that) {
case _ContactDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContactDto value)?  $default,){
final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Role role,  int id,  String name,  String email,  bool online,  DateTime? lastSeenAt,  bool isActive,  bool canMessage,  String? avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
return $default(_that.role,_that.id,_that.name,_that.email,_that.online,_that.lastSeenAt,_that.isActive,_that.canMessage,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Role role,  int id,  String name,  String email,  bool online,  DateTime? lastSeenAt,  bool isActive,  bool canMessage,  String? avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _ContactDto():
return $default(_that.role,_that.id,_that.name,_that.email,_that.online,_that.lastSeenAt,_that.isActive,_that.canMessage,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Role role,  int id,  String name,  String email,  bool online,  DateTime? lastSeenAt,  bool isActive,  bool canMessage,  String? avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _ContactDto() when $default != null:
return $default(_that.role,_that.id,_that.name,_that.email,_that.online,_that.lastSeenAt,_that.isActive,_that.canMessage,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContactDto implements ContactDto {
  const _ContactDto({required this.role, required this.id, required this.name, required this.email, this.online = false, this.lastSeenAt, this.isActive = true, this.canMessage = true, this.avatarUrl});
  factory _ContactDto.fromJson(Map<String, dynamic> json) => _$ContactDtoFromJson(json);

@override final  Role role;
@override final  int id;
@override final  String name;
@override final  String email;
@override@JsonKey() final  bool online;
@override final  DateTime? lastSeenAt;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  bool canMessage;
/// Profile photo, relative to the API base (`/api/v1/avatars/...`).
@override final  String? avatarUrl;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContactDtoCopyWith<_ContactDto> get copyWith => __$ContactDtoCopyWithImpl<_ContactDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContactDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContactDto&&(identical(other.role, role) || other.role == role)&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.online, online) || other.online == online)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.canMessage, canMessage) || other.canMessage == canMessage)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,role,id,name,email,online,lastSeenAt,isActive,canMessage,avatarUrl);
}

@override
String toString() {
    return 'ContactDto(role: $role, id: $id, name: $name, email: $email, online: $online, lastSeenAt: $lastSeenAt, isActive: $isActive, canMessage: $canMessage, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$ContactDtoCopyWith<$Res> implements $ContactDtoCopyWith<$Res> {
  factory _$ContactDtoCopyWith(_ContactDto value, $Res Function(_ContactDto) _then) = __$ContactDtoCopyWithImpl;
@override @useResult
$Res call({
 Role role, int id, String name, String email, bool online, DateTime? lastSeenAt, bool isActive, bool canMessage, String? avatarUrl
});




}
/// @nodoc
class __$ContactDtoCopyWithImpl<$Res>
    implements _$ContactDtoCopyWith<$Res> {
  __$ContactDtoCopyWithImpl(this._self, this._then);

  final _ContactDto _self;
  final $Res Function(_ContactDto) _then;

/// Create a copy of ContactDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? id = null,Object? name = null,Object? email = null,Object? online = null,Object? lastSeenAt = freezed,Object? isActive = null,Object? canMessage = null,Object? avatarUrl = freezed,}) {
  return _then(_ContactDto(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as Role,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,canMessage: null == canMessage ? _self.canMessage : canMessage // ignore: cast_nullable_to_non_nullable
as bool,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ConversationResponseDto {

 ContactDto get contact; MessageResponseDto? get lastMessage; int get unreadCount;
/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationResponseDtoCopyWith<ConversationResponseDto> get copyWith => _$ConversationResponseDtoCopyWithImpl<ConversationResponseDto>(this as ConversationResponseDto, _$identity);

  /// Serializes this ConversationResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ConversationResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationResponseDto&&(identical(other.contact, _this.contact) || other.contact == _this.contact)&&(identical(other.lastMessage, _this.lastMessage) || other.lastMessage == _this.lastMessage)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ConversationResponseDto;
  return Object.hash(runtimeType,_this.contact,_this.lastMessage,_this.unreadCount);
}

@override
String toString() {
  final _this = this as ConversationResponseDto;
  return 'ConversationResponseDto(contact: ${_this.contact}, lastMessage: ${_this.lastMessage}, unreadCount: ${_this.unreadCount})';
}


}

/// @nodoc
abstract mixin class $ConversationResponseDtoCopyWith<$Res>  {
  factory $ConversationResponseDtoCopyWith(ConversationResponseDto value, $Res Function(ConversationResponseDto) _then) = _$ConversationResponseDtoCopyWithImpl;
@useResult
$Res call({
 ContactDto contact, MessageResponseDto? lastMessage, int unreadCount
});


$ContactDtoCopyWith<$Res> get contact;$MessageResponseDtoCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class _$ConversationResponseDtoCopyWithImpl<$Res>
    implements $ConversationResponseDtoCopyWith<$Res> {
  _$ConversationResponseDtoCopyWithImpl(this._self, this._then);

  final ConversationResponseDto _self;
  final $Res Function(ConversationResponseDto) _then;

/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contact = null,Object? lastMessage = freezed,Object? unreadCount = null,}) {
  return _then(ConversationResponseDto(
contact: null == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as ContactDto,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as MessageResponseDto?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContactDtoCopyWith<$Res> get contact {
  
  return $ContactDtoCopyWith<$Res>(_self.contact, (value) {
    return _then(_self.copyWith(contact: value));
  });
}/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MessageResponseDtoCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $MessageResponseDtoCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [ConversationResponseDto].
extension ConversationResponseDtoPatterns on ConversationResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ConversationResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ContactDto contact,  MessageResponseDto? lastMessage,  int unreadCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationResponseDto() when $default != null:
return $default(_that.contact,_that.lastMessage,_that.unreadCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ContactDto contact,  MessageResponseDto? lastMessage,  int unreadCount)  $default,) {final _that = this;
switch (_that) {
case _ConversationResponseDto():
return $default(_that.contact,_that.lastMessage,_that.unreadCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ContactDto contact,  MessageResponseDto? lastMessage,  int unreadCount)?  $default,) {final _that = this;
switch (_that) {
case _ConversationResponseDto() when $default != null:
return $default(_that.contact,_that.lastMessage,_that.unreadCount);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ConversationResponseDto implements ConversationResponseDto {
  const _ConversationResponseDto({required this.contact, this.lastMessage, required this.unreadCount});
  factory _ConversationResponseDto.fromJson(Map<String, dynamic> json) => _$ConversationResponseDtoFromJson(json);

@override final  ContactDto contact;
@override final  MessageResponseDto? lastMessage;
@override final  int unreadCount;

/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationResponseDtoCopyWith<_ConversationResponseDto> get copyWith => __$ConversationResponseDtoCopyWithImpl<_ConversationResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationResponseDto&&(identical(other.contact, contact) || other.contact == contact)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,contact,lastMessage,unreadCount);
}

@override
String toString() {
    return 'ConversationResponseDto(contact: $contact, lastMessage: $lastMessage, unreadCount: $unreadCount)';
}


}

/// @nodoc
abstract mixin class _$ConversationResponseDtoCopyWith<$Res> implements $ConversationResponseDtoCopyWith<$Res> {
  factory _$ConversationResponseDtoCopyWith(_ConversationResponseDto value, $Res Function(_ConversationResponseDto) _then) = __$ConversationResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 ContactDto contact, MessageResponseDto? lastMessage, int unreadCount
});


@override $ContactDtoCopyWith<$Res> get contact;@override $MessageResponseDtoCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class __$ConversationResponseDtoCopyWithImpl<$Res>
    implements _$ConversationResponseDtoCopyWith<$Res> {
  __$ConversationResponseDtoCopyWithImpl(this._self, this._then);

  final _ConversationResponseDto _self;
  final $Res Function(_ConversationResponseDto) _then;

/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? contact = null,Object? lastMessage = freezed,Object? unreadCount = null,}) {
  return _then(_ConversationResponseDto(
contact: null == contact ? _self.contact : contact // ignore: cast_nullable_to_non_nullable
as ContactDto,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as MessageResponseDto?,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ContactDtoCopyWith<$Res> get contact {
  
  return $ContactDtoCopyWith<$Res>(_self.contact, (value) {
    return _then(_self.copyWith(contact: value));
  });
}/// Create a copy of ConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MessageResponseDtoCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $MessageResponseDtoCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}

// dart format on

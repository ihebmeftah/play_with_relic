// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReportFigureDto {

 String get label; String get value;
/// Create a copy of ReportFigureDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportFigureDtoCopyWith<ReportFigureDto> get copyWith => _$ReportFigureDtoCopyWithImpl<ReportFigureDto>(this as ReportFigureDto, _$identity);

  /// Serializes this ReportFigureDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportFigureDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportFigureDto&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportFigureDto;
  return Object.hash(runtimeType,_this.label,_this.value);
}

@override
String toString() {
  final _this = this as ReportFigureDto;
  return 'ReportFigureDto(label: ${_this.label}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $ReportFigureDtoCopyWith<$Res>  {
  factory $ReportFigureDtoCopyWith(ReportFigureDto value, $Res Function(ReportFigureDto) _then) = _$ReportFigureDtoCopyWithImpl;
@useResult
$Res call({
 String label, String value
});




}
/// @nodoc
class _$ReportFigureDtoCopyWithImpl<$Res>
    implements $ReportFigureDtoCopyWith<$Res> {
  _$ReportFigureDtoCopyWithImpl(this._self, this._then);

  final ReportFigureDto _self;
  final $Res Function(ReportFigureDto) _then;

/// Create a copy of ReportFigureDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? value = null,}) {
  return _then(ReportFigureDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportFigureDto].
extension ReportFigureDtoPatterns on ReportFigureDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportFigureDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportFigureDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportFigureDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportFigureDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportFigureDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportFigureDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportFigureDto() when $default != null:
return $default(_that.label,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  String value)  $default,) {final _that = this;
switch (_that) {
case _ReportFigureDto():
return $default(_that.label,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  String value)?  $default,) {final _that = this;
switch (_that) {
case _ReportFigureDto() when $default != null:
return $default(_that.label,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportFigureDto implements ReportFigureDto {
  const _ReportFigureDto({required this.label, required this.value});
  factory _ReportFigureDto.fromJson(Map<String, dynamic> json) => _$ReportFigureDtoFromJson(json);

@override final  String label;
@override final  String value;

/// Create a copy of ReportFigureDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportFigureDtoCopyWith<_ReportFigureDto> get copyWith => __$ReportFigureDtoCopyWithImpl<_ReportFigureDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportFigureDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportFigureDto&&(identical(other.label, label) || other.label == label)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,value);
}

@override
String toString() {
    return 'ReportFigureDto(label: $label, value: $value)';
}


}

/// @nodoc
abstract mixin class _$ReportFigureDtoCopyWith<$Res> implements $ReportFigureDtoCopyWith<$Res> {
  factory _$ReportFigureDtoCopyWith(_ReportFigureDto value, $Res Function(_ReportFigureDto) _then) = __$ReportFigureDtoCopyWithImpl;
@override @useResult
$Res call({
 String label, String value
});




}
/// @nodoc
class __$ReportFigureDtoCopyWithImpl<$Res>
    implements _$ReportFigureDtoCopyWith<$Res> {
  __$ReportFigureDtoCopyWithImpl(this._self, this._then);

  final _ReportFigureDto _self;
  final $Res Function(_ReportFigureDto) _then;

/// Create a copy of ReportFigureDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? value = null,}) {
  return _then(_ReportFigureDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReportColumnDto {

 String get label; int get flex; bool get numeric;
/// Create a copy of ReportColumnDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportColumnDtoCopyWith<ReportColumnDto> get copyWith => _$ReportColumnDtoCopyWithImpl<ReportColumnDto>(this as ReportColumnDto, _$identity);

  /// Serializes this ReportColumnDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportColumnDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportColumnDto&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.flex, _this.flex) || other.flex == _this.flex)&&(identical(other.numeric, _this.numeric) || other.numeric == _this.numeric));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportColumnDto;
  return Object.hash(runtimeType,_this.label,_this.flex,_this.numeric);
}

@override
String toString() {
  final _this = this as ReportColumnDto;
  return 'ReportColumnDto(label: ${_this.label}, flex: ${_this.flex}, numeric: ${_this.numeric})';
}


}

/// @nodoc
abstract mixin class $ReportColumnDtoCopyWith<$Res>  {
  factory $ReportColumnDtoCopyWith(ReportColumnDto value, $Res Function(ReportColumnDto) _then) = _$ReportColumnDtoCopyWithImpl;
@useResult
$Res call({
 String label, int flex, bool numeric
});




}
/// @nodoc
class _$ReportColumnDtoCopyWithImpl<$Res>
    implements $ReportColumnDtoCopyWith<$Res> {
  _$ReportColumnDtoCopyWithImpl(this._self, this._then);

  final ReportColumnDto _self;
  final $Res Function(ReportColumnDto) _then;

/// Create a copy of ReportColumnDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? flex = null,Object? numeric = null,}) {
  return _then(ReportColumnDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,flex: null == flex ? _self.flex : flex // ignore: cast_nullable_to_non_nullable
as int,numeric: null == numeric ? _self.numeric : numeric // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportColumnDto].
extension ReportColumnDtoPatterns on ReportColumnDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportColumnDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportColumnDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportColumnDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportColumnDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportColumnDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportColumnDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  int flex,  bool numeric)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportColumnDto() when $default != null:
return $default(_that.label,_that.flex,_that.numeric);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  int flex,  bool numeric)  $default,) {final _that = this;
switch (_that) {
case _ReportColumnDto():
return $default(_that.label,_that.flex,_that.numeric);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  int flex,  bool numeric)?  $default,) {final _that = this;
switch (_that) {
case _ReportColumnDto() when $default != null:
return $default(_that.label,_that.flex,_that.numeric);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReportColumnDto implements ReportColumnDto {
  const _ReportColumnDto({required this.label, required this.flex, required this.numeric});
  factory _ReportColumnDto.fromJson(Map<String, dynamic> json) => _$ReportColumnDtoFromJson(json);

@override final  String label;
@override final  int flex;
@override final  bool numeric;

/// Create a copy of ReportColumnDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportColumnDtoCopyWith<_ReportColumnDto> get copyWith => __$ReportColumnDtoCopyWithImpl<_ReportColumnDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportColumnDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportColumnDto&&(identical(other.label, label) || other.label == label)&&(identical(other.flex, flex) || other.flex == flex)&&(identical(other.numeric, numeric) || other.numeric == numeric));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,label,flex,numeric);
}

@override
String toString() {
    return 'ReportColumnDto(label: $label, flex: $flex, numeric: $numeric)';
}


}

/// @nodoc
abstract mixin class _$ReportColumnDtoCopyWith<$Res> implements $ReportColumnDtoCopyWith<$Res> {
  factory _$ReportColumnDtoCopyWith(_ReportColumnDto value, $Res Function(_ReportColumnDto) _then) = __$ReportColumnDtoCopyWithImpl;
@override @useResult
$Res call({
 String label, int flex, bool numeric
});




}
/// @nodoc
class __$ReportColumnDtoCopyWithImpl<$Res>
    implements _$ReportColumnDtoCopyWith<$Res> {
  __$ReportColumnDtoCopyWithImpl(this._self, this._then);

  final _ReportColumnDto _self;
  final $Res Function(_ReportColumnDto) _then;

/// Create a copy of ReportColumnDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? flex = null,Object? numeric = null,}) {
  return _then(_ReportColumnDto(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,flex: null == flex ? _self.flex : flex // ignore: cast_nullable_to_non_nullable
as int,numeric: null == numeric ? _self.numeric : numeric // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ReportResponseDto {

 ReportType get type; String get title; String get subtitle; String get generatedAt; List<ReportFigureDto> get summary; List<ReportColumnDto> get columns; List<List<String>> get rows;
/// Create a copy of ReportResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportResponseDtoCopyWith<ReportResponseDto> get copyWith => _$ReportResponseDtoCopyWithImpl<ReportResponseDto>(this as ReportResponseDto, _$identity);

  /// Serializes this ReportResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReportResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportResponseDto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt)&&const DeepCollectionEquality().equals(other.summary, _this.summary)&&const DeepCollectionEquality().equals(other.columns, _this.columns)&&const DeepCollectionEquality().equals(other.rows, _this.rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReportResponseDto;
  return Object.hash(runtimeType,_this.type,_this.title,_this.subtitle,_this.generatedAt,const DeepCollectionEquality().hash(_this.summary),const DeepCollectionEquality().hash(_this.columns),const DeepCollectionEquality().hash(_this.rows));
}

@override
String toString() {
  final _this = this as ReportResponseDto;
  return 'ReportResponseDto(type: ${_this.type}, title: ${_this.title}, subtitle: ${_this.subtitle}, generatedAt: ${_this.generatedAt}, summary: ${_this.summary}, columns: ${_this.columns}, rows: ${_this.rows})';
}


}

/// @nodoc
abstract mixin class $ReportResponseDtoCopyWith<$Res>  {
  factory $ReportResponseDtoCopyWith(ReportResponseDto value, $Res Function(ReportResponseDto) _then) = _$ReportResponseDtoCopyWithImpl;
@useResult
$Res call({
 ReportType type, String title, String subtitle, String generatedAt, List<ReportFigureDto> summary, List<ReportColumnDto> columns, List<List<String>> rows
});




}
/// @nodoc
class _$ReportResponseDtoCopyWithImpl<$Res>
    implements $ReportResponseDtoCopyWith<$Res> {
  _$ReportResponseDtoCopyWithImpl(this._self, this._then);

  final ReportResponseDto _self;
  final $Res Function(ReportResponseDto) _then;

/// Create a copy of ReportResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? title = null,Object? subtitle = null,Object? generatedAt = null,Object? summary = null,Object? columns = null,Object? rows = null,}) {
  return _then(ReportResponseDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ReportType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as List<ReportFigureDto>,columns: null == columns ? _self.columns : columns // ignore: cast_nullable_to_non_nullable
as List<ReportColumnDto>,rows: null == rows ? _self.rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<String>>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportResponseDto].
extension ReportResponseDtoPatterns on ReportResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ReportResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReportResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReportType type,  String title,  String subtitle,  String generatedAt,  List<ReportFigureDto> summary,  List<ReportColumnDto> columns,  List<List<String>> rows)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportResponseDto() when $default != null:
return $default(_that.type,_that.title,_that.subtitle,_that.generatedAt,_that.summary,_that.columns,_that.rows);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReportType type,  String title,  String subtitle,  String generatedAt,  List<ReportFigureDto> summary,  List<ReportColumnDto> columns,  List<List<String>> rows)  $default,) {final _that = this;
switch (_that) {
case _ReportResponseDto():
return $default(_that.type,_that.title,_that.subtitle,_that.generatedAt,_that.summary,_that.columns,_that.rows);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReportType type,  String title,  String subtitle,  String generatedAt,  List<ReportFigureDto> summary,  List<ReportColumnDto> columns,  List<List<String>> rows)?  $default,) {final _that = this;
switch (_that) {
case _ReportResponseDto() when $default != null:
return $default(_that.type,_that.title,_that.subtitle,_that.generatedAt,_that.summary,_that.columns,_that.rows);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _ReportResponseDto implements ReportResponseDto {
  const _ReportResponseDto({required this.type, required this.title, required this.subtitle, required this.generatedAt, required  List<ReportFigureDto> summary, required  List<ReportColumnDto> columns, required  List<List<String>> rows}): _summary = summary,_columns = columns,_rows = rows;
  factory _ReportResponseDto.fromJson(Map<String, dynamic> json) => _$ReportResponseDtoFromJson(json);

@override final  ReportType type;
@override final  String title;
@override final  String subtitle;
@override final  String generatedAt;
 final  List<ReportFigureDto> _summary;
@override List<ReportFigureDto> get summary {
  if (_summary is EqualUnmodifiableListView) return _summary;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_summary);
}

 final  List<ReportColumnDto> _columns;
@override List<ReportColumnDto> get columns {
  if (_columns is EqualUnmodifiableListView) return _columns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_columns);
}

 final  List<List<String>> _rows;
@override List<List<String>> get rows {
  if (_rows is EqualUnmodifiableListView) return _rows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rows);
}


/// Create a copy of ReportResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportResponseDtoCopyWith<_ReportResponseDto> get copyWith => __$ReportResponseDtoCopyWithImpl<_ReportResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReportResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportResponseDto&&(identical(other.type, type) || other.type == type)&&(identical(other.title, title) || other.title == title)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&const DeepCollectionEquality().equals(other.summary, _summary)&&const DeepCollectionEquality().equals(other.columns, _columns)&&const DeepCollectionEquality().equals(other.rows, _rows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,title,subtitle,generatedAt,const DeepCollectionEquality().hash(_summary),const DeepCollectionEquality().hash(_columns),const DeepCollectionEquality().hash(_rows));
}

@override
String toString() {
    return 'ReportResponseDto(type: $type, title: $title, subtitle: $subtitle, generatedAt: $generatedAt, summary: $summary, columns: $columns, rows: $rows)';
}


}

/// @nodoc
abstract mixin class _$ReportResponseDtoCopyWith<$Res> implements $ReportResponseDtoCopyWith<$Res> {
  factory _$ReportResponseDtoCopyWith(_ReportResponseDto value, $Res Function(_ReportResponseDto) _then) = __$ReportResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 ReportType type, String title, String subtitle, String generatedAt, List<ReportFigureDto> summary, List<ReportColumnDto> columns, List<List<String>> rows
});




}
/// @nodoc
class __$ReportResponseDtoCopyWithImpl<$Res>
    implements _$ReportResponseDtoCopyWith<$Res> {
  __$ReportResponseDtoCopyWithImpl(this._self, this._then);

  final _ReportResponseDto _self;
  final $Res Function(_ReportResponseDto) _then;

/// Create a copy of ReportResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? title = null,Object? subtitle = null,Object? generatedAt = null,Object? summary = null,Object? columns = null,Object? rows = null,}) {
  return _then(_ReportResponseDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ReportType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,subtitle: null == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self._summary : summary // ignore: cast_nullable_to_non_nullable
as List<ReportFigureDto>,columns: null == columns ? _self._columns : columns // ignore: cast_nullable_to_non_nullable
as List<ReportColumnDto>,rows: null == rows ? _self._rows : rows // ignore: cast_nullable_to_non_nullable
as List<List<String>>,
  ));
}


}

// dart format on

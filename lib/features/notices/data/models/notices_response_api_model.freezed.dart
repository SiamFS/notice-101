// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notices_response_api_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NoticesResponseApiModel {

 DateTime get serverTime; List<NoticeApiModel> get notices;
/// Create a copy of NoticesResponseApiModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesResponseApiModelCopyWith<NoticesResponseApiModel> get copyWith => _$NoticesResponseApiModelCopyWithImpl<NoticesResponseApiModel>(this as NoticesResponseApiModel, _$identity);

  /// Serializes this NoticesResponseApiModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticesResponseApiModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesResponseApiModel&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&const DeepCollectionEquality().equals(other.notices, _this.notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticesResponseApiModel;
  return Object.hash(runtimeType,_this.serverTime,const DeepCollectionEquality().hash(_this.notices));
}

@override
String toString() {
  final _this = this as NoticesResponseApiModel;
  return 'NoticesResponseApiModel(serverTime: ${_this.serverTime}, notices: ${_this.notices})';
}


}

/// @nodoc
abstract mixin class $NoticesResponseApiModelCopyWith<$Res>  {
  factory $NoticesResponseApiModelCopyWith(NoticesResponseApiModel value, $Res Function(NoticesResponseApiModel) _then) = _$NoticesResponseApiModelCopyWithImpl;
@useResult
$Res call({
 DateTime serverTime, List<NoticeApiModel> notices
});




}
/// @nodoc
class _$NoticesResponseApiModelCopyWithImpl<$Res>
    implements $NoticesResponseApiModelCopyWith<$Res> {
  _$NoticesResponseApiModelCopyWithImpl(this._self, this._then);

  final NoticesResponseApiModel _self;
  final $Res Function(NoticesResponseApiModel) _then;

/// Create a copy of NoticesResponseApiModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(NoticesResponseApiModel(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeApiModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesResponseApiModel].
extension NoticesResponseApiModelPatterns on NoticesResponseApiModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesResponseApiModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesResponseApiModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesResponseApiModel value)  $default,){
final _that = this;
switch (_that) {
case _NoticesResponseApiModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesResponseApiModel value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesResponseApiModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime serverTime,  List<NoticeApiModel> notices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesResponseApiModel() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime serverTime,  List<NoticeApiModel> notices)  $default,) {final _that = this;
switch (_that) {
case _NoticesResponseApiModel():
return $default(_that.serverTime,_that.notices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime serverTime,  List<NoticeApiModel> notices)?  $default,) {final _that = this;
switch (_that) {
case _NoticesResponseApiModel() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticesResponseApiModel extends NoticesResponseApiModel {
  const _NoticesResponseApiModel({required this.serverTime, required  List<NoticeApiModel> notices}): _notices = notices,super._();
  factory _NoticesResponseApiModel.fromJson(Map<String, dynamic> json) => _$NoticesResponseApiModelFromJson(json);

@override final  DateTime serverTime;
 final  List<NoticeApiModel> _notices;
@override List<NoticeApiModel> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}


/// Create a copy of NoticesResponseApiModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesResponseApiModelCopyWith<_NoticesResponseApiModel> get copyWith => __$NoticesResponseApiModelCopyWithImpl<_NoticesResponseApiModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticesResponseApiModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesResponseApiModel&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.notices, _notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,const DeepCollectionEquality().hash(_notices));
}

@override
String toString() {
    return 'NoticesResponseApiModel(serverTime: $serverTime, notices: $notices)';
}


}

/// @nodoc
abstract mixin class _$NoticesResponseApiModelCopyWith<$Res> implements $NoticesResponseApiModelCopyWith<$Res> {
  factory _$NoticesResponseApiModelCopyWith(_NoticesResponseApiModel value, $Res Function(_NoticesResponseApiModel) _then) = __$NoticesResponseApiModelCopyWithImpl;
@override @useResult
$Res call({
 DateTime serverTime, List<NoticeApiModel> notices
});




}
/// @nodoc
class __$NoticesResponseApiModelCopyWithImpl<$Res>
    implements _$NoticesResponseApiModelCopyWith<$Res> {
  __$NoticesResponseApiModelCopyWithImpl(this._self, this._then);

  final _NoticesResponseApiModel _self;
  final $Res Function(_NoticesResponseApiModel) _then;

/// Create a copy of NoticesResponseApiModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(_NoticesResponseApiModel(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as DateTime,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeApiModel>,
  ));
}


}

// dart format on

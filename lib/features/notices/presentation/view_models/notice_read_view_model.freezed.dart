// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_read_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeReadState {

/// Marked read here, saving or saved. Removed only by a rollback.
 Set<String> get readIds;/// Saves still waiting for the server.
 Set<String> get pendingIds;/// The latest rolled-back save.
 ReadSaveFailure? get failure;
/// Create a copy of NoticeReadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeReadStateCopyWith<NoticeReadState> get copyWith => _$NoticeReadStateCopyWithImpl<NoticeReadState>(this as NoticeReadState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeReadState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeReadState&&const DeepCollectionEquality().equals(other.readIds, _this.readIds)&&const DeepCollectionEquality().equals(other.pendingIds, _this.pendingIds)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as NoticeReadState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.readIds),const DeepCollectionEquality().hash(_this.pendingIds),_this.failure);
}

@override
String toString() {
  final _this = this as NoticeReadState;
  return 'NoticeReadState(readIds: ${_this.readIds}, pendingIds: ${_this.pendingIds}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $NoticeReadStateCopyWith<$Res>  {
  factory $NoticeReadStateCopyWith(NoticeReadState value, $Res Function(NoticeReadState) _then) = _$NoticeReadStateCopyWithImpl;
@useResult
$Res call({
 Set<String> readIds, Set<String> pendingIds, ReadSaveFailure? failure
});




}
/// @nodoc
class _$NoticeReadStateCopyWithImpl<$Res>
    implements $NoticeReadStateCopyWith<$Res> {
  _$NoticeReadStateCopyWithImpl(this._self, this._then);

  final NoticeReadState _self;
  final $Res Function(NoticeReadState) _then;

/// Create a copy of NoticeReadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? readIds = null,Object? pendingIds = null,Object? failure = freezed,}) {
  return _then(NoticeReadState(
readIds: null == readIds ? _self.readIds : readIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingIds: null == pendingIds ? _self.pendingIds : pendingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ReadSaveFailure?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeReadState].
extension NoticeReadStatePatterns on NoticeReadState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeReadState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeReadState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeReadState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeReadState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeReadState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeReadState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<String> readIds,  Set<String> pendingIds,  ReadSaveFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeReadState() when $default != null:
return $default(_that.readIds,_that.pendingIds,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<String> readIds,  Set<String> pendingIds,  ReadSaveFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _NoticeReadState():
return $default(_that.readIds,_that.pendingIds,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<String> readIds,  Set<String> pendingIds,  ReadSaveFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _NoticeReadState() when $default != null:
return $default(_that.readIds,_that.pendingIds,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeReadState implements NoticeReadState {
  const _NoticeReadState({ Set<String> readIds = const <String>{},  Set<String> pendingIds = const <String>{}, this.failure}): _readIds = readIds,_pendingIds = pendingIds;
  

/// Marked read here, saving or saved. Removed only by a rollback.
 final  Set<String> _readIds;
/// Marked read here, saving or saved. Removed only by a rollback.
@override@JsonKey() Set<String> get readIds {
  if (_readIds is EqualUnmodifiableSetView) return _readIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_readIds);
}

/// Saves still waiting for the server.
 final  Set<String> _pendingIds;
/// Saves still waiting for the server.
@override@JsonKey() Set<String> get pendingIds {
  if (_pendingIds is EqualUnmodifiableSetView) return _pendingIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingIds);
}

/// The latest rolled-back save.
@override final  ReadSaveFailure? failure;

/// Create a copy of NoticeReadState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeReadStateCopyWith<_NoticeReadState> get copyWith => __$NoticeReadStateCopyWithImpl<_NoticeReadState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeReadState&&const DeepCollectionEquality().equals(other.readIds, _readIds)&&const DeepCollectionEquality().equals(other.pendingIds, _pendingIds)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_readIds),const DeepCollectionEquality().hash(_pendingIds),failure);
}

@override
String toString() {
    return 'NoticeReadState(readIds: $readIds, pendingIds: $pendingIds, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$NoticeReadStateCopyWith<$Res> implements $NoticeReadStateCopyWith<$Res> {
  factory _$NoticeReadStateCopyWith(_NoticeReadState value, $Res Function(_NoticeReadState) _then) = __$NoticeReadStateCopyWithImpl;
@override @useResult
$Res call({
 Set<String> readIds, Set<String> pendingIds, ReadSaveFailure? failure
});




}
/// @nodoc
class __$NoticeReadStateCopyWithImpl<$Res>
    implements _$NoticeReadStateCopyWith<$Res> {
  __$NoticeReadStateCopyWithImpl(this._self, this._then);

  final _NoticeReadState _self;
  final $Res Function(_NoticeReadState) _then;

/// Create a copy of NoticeReadState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? readIds = null,Object? pendingIds = null,Object? failure = freezed,}) {
  return _then(_NoticeReadState(
readIds: null == readIds ? _self._readIds : readIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingIds: null == pendingIds ? _self._pendingIds : pendingIds // ignore: cast_nullable_to_non_nullable
as Set<String>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as ReadSaveFailure?,
  ));
}


}

// dart format on

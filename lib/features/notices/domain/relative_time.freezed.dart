// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'relative_time.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RelativeTime {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RelativeTime);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RelativeTime()';
}


}

/// @nodoc
class $RelativeTimeCopyWith<$Res>  {
$RelativeTimeCopyWith(RelativeTime _, $Res Function(RelativeTime) __);
}


/// Adds pattern-matching-related methods to [RelativeTime].
extension RelativeTimePatterns on RelativeTime {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( JustNow value)?  justNow,TResult Function( MinutesAgo value)?  minutesAgo,TResult Function( HoursAgo value)?  hoursAgo,TResult Function( Yesterday value)?  yesterday,TResult Function( OnWeekday value)?  onWeekday,TResult Function( OnDate value)?  onDate,required TResult orElse(),}){
final _that = this;
switch (_that) {
case JustNow() when justNow != null:
return justNow(_that);case MinutesAgo() when minutesAgo != null:
return minutesAgo(_that);case HoursAgo() when hoursAgo != null:
return hoursAgo(_that);case Yesterday() when yesterday != null:
return yesterday(_that);case OnWeekday() when onWeekday != null:
return onWeekday(_that);case OnDate() when onDate != null:
return onDate(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( JustNow value)  justNow,required TResult Function( MinutesAgo value)  minutesAgo,required TResult Function( HoursAgo value)  hoursAgo,required TResult Function( Yesterday value)  yesterday,required TResult Function( OnWeekday value)  onWeekday,required TResult Function( OnDate value)  onDate,}){
final _that = this;
switch (_that) {
case JustNow():
return justNow(_that);case MinutesAgo():
return minutesAgo(_that);case HoursAgo():
return hoursAgo(_that);case Yesterday():
return yesterday(_that);case OnWeekday():
return onWeekday(_that);case OnDate():
return onDate(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( JustNow value)?  justNow,TResult? Function( MinutesAgo value)?  minutesAgo,TResult? Function( HoursAgo value)?  hoursAgo,TResult? Function( Yesterday value)?  yesterday,TResult? Function( OnWeekday value)?  onWeekday,TResult? Function( OnDate value)?  onDate,}){
final _that = this;
switch (_that) {
case JustNow() when justNow != null:
return justNow(_that);case MinutesAgo() when minutesAgo != null:
return minutesAgo(_that);case HoursAgo() when hoursAgo != null:
return hoursAgo(_that);case Yesterday() when yesterday != null:
return yesterday(_that);case OnWeekday() when onWeekday != null:
return onWeekday(_that);case OnDate() when onDate != null:
return onDate(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  justNow,TResult Function( int minutes)?  minutesAgo,TResult Function( int hours)?  hoursAgo,TResult Function()?  yesterday,TResult Function( int weekday)?  onWeekday,TResult Function( DateTime date)?  onDate,required TResult orElse(),}) {final _that = this;
switch (_that) {
case JustNow() when justNow != null:
return justNow();case MinutesAgo() when minutesAgo != null:
return minutesAgo(_that.minutes);case HoursAgo() when hoursAgo != null:
return hoursAgo(_that.hours);case Yesterday() when yesterday != null:
return yesterday();case OnWeekday() when onWeekday != null:
return onWeekday(_that.weekday);case OnDate() when onDate != null:
return onDate(_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  justNow,required TResult Function( int minutes)  minutesAgo,required TResult Function( int hours)  hoursAgo,required TResult Function()  yesterday,required TResult Function( int weekday)  onWeekday,required TResult Function( DateTime date)  onDate,}) {final _that = this;
switch (_that) {
case JustNow():
return justNow();case MinutesAgo():
return minutesAgo(_that.minutes);case HoursAgo():
return hoursAgo(_that.hours);case Yesterday():
return yesterday();case OnWeekday():
return onWeekday(_that.weekday);case OnDate():
return onDate(_that.date);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  justNow,TResult? Function( int minutes)?  minutesAgo,TResult? Function( int hours)?  hoursAgo,TResult? Function()?  yesterday,TResult? Function( int weekday)?  onWeekday,TResult? Function( DateTime date)?  onDate,}) {final _that = this;
switch (_that) {
case JustNow() when justNow != null:
return justNow();case MinutesAgo() when minutesAgo != null:
return minutesAgo(_that.minutes);case HoursAgo() when hoursAgo != null:
return hoursAgo(_that.hours);case Yesterday() when yesterday != null:
return yesterday();case OnWeekday() when onWeekday != null:
return onWeekday(_that.weekday);case OnDate() when onDate != null:
return onDate(_that.date);case _:
  return null;

}
}

}

/// @nodoc


class JustNow extends RelativeTime {
  const JustNow(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JustNow);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RelativeTime.justNow()';
}


}




/// @nodoc


class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes): super._();
  

 final  int minutes;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MinutesAgoCopyWith<MinutesAgo> get copyWith => _$MinutesAgoCopyWithImpl<MinutesAgo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MinutesAgo&&(identical(other.minutes, minutes) || other.minutes == minutes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,minutes);
}

@override
String toString() {
    return 'RelativeTime.minutesAgo(minutes: $minutes)';
}


}

/// @nodoc
abstract mixin class $MinutesAgoCopyWith<$Res> implements $RelativeTimeCopyWith<$Res> {
  factory $MinutesAgoCopyWith(MinutesAgo value, $Res Function(MinutesAgo) _then) = _$MinutesAgoCopyWithImpl;
@useResult
$Res call({
 int minutes
});




}
/// @nodoc
class _$MinutesAgoCopyWithImpl<$Res>
    implements $MinutesAgoCopyWith<$Res> {
  _$MinutesAgoCopyWithImpl(this._self, this._then);

  final MinutesAgo _self;
  final $Res Function(MinutesAgo) _then;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? minutes = null,}) {
  return _then(MinutesAgo(
null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours): super._();
  

 final  int hours;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HoursAgoCopyWith<HoursAgo> get copyWith => _$HoursAgoCopyWithImpl<HoursAgo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HoursAgo&&(identical(other.hours, hours) || other.hours == hours));
}


@override
int get hashCode {
    return Object.hash(runtimeType,hours);
}

@override
String toString() {
    return 'RelativeTime.hoursAgo(hours: $hours)';
}


}

/// @nodoc
abstract mixin class $HoursAgoCopyWith<$Res> implements $RelativeTimeCopyWith<$Res> {
  factory $HoursAgoCopyWith(HoursAgo value, $Res Function(HoursAgo) _then) = _$HoursAgoCopyWithImpl;
@useResult
$Res call({
 int hours
});




}
/// @nodoc
class _$HoursAgoCopyWithImpl<$Res>
    implements $HoursAgoCopyWith<$Res> {
  _$HoursAgoCopyWithImpl(this._self, this._then);

  final HoursAgo _self;
  final $Res Function(HoursAgo) _then;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? hours = null,}) {
  return _then(HoursAgo(
null == hours ? _self.hours : hours // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class Yesterday extends RelativeTime {
  const Yesterday(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Yesterday);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RelativeTime.yesterday()';
}


}




/// @nodoc


class OnWeekday extends RelativeTime {
  const OnWeekday(this.weekday): super._();
  

 final  int weekday;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnWeekdayCopyWith<OnWeekday> get copyWith => _$OnWeekdayCopyWithImpl<OnWeekday>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnWeekday&&(identical(other.weekday, weekday) || other.weekday == weekday));
}


@override
int get hashCode {
    return Object.hash(runtimeType,weekday);
}

@override
String toString() {
    return 'RelativeTime.onWeekday(weekday: $weekday)';
}


}

/// @nodoc
abstract mixin class $OnWeekdayCopyWith<$Res> implements $RelativeTimeCopyWith<$Res> {
  factory $OnWeekdayCopyWith(OnWeekday value, $Res Function(OnWeekday) _then) = _$OnWeekdayCopyWithImpl;
@useResult
$Res call({
 int weekday
});




}
/// @nodoc
class _$OnWeekdayCopyWithImpl<$Res>
    implements $OnWeekdayCopyWith<$Res> {
  _$OnWeekdayCopyWithImpl(this._self, this._then);

  final OnWeekday _self;
  final $Res Function(OnWeekday) _then;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? weekday = null,}) {
  return _then(OnWeekday(
null == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class OnDate extends RelativeTime {
  const OnDate(this.date): super._();
  

 final  DateTime date;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnDateCopyWith<OnDate> get copyWith => _$OnDateCopyWithImpl<OnDate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnDate&&(identical(other.date, date) || other.date == date));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date);
}

@override
String toString() {
    return 'RelativeTime.onDate(date: $date)';
}


}

/// @nodoc
abstract mixin class $OnDateCopyWith<$Res> implements $RelativeTimeCopyWith<$Res> {
  factory $OnDateCopyWith(OnDate value, $Res Function(OnDate) _then) = _$OnDateCopyWithImpl;
@useResult
$Res call({
 DateTime date
});




}
/// @nodoc
class _$OnDateCopyWithImpl<$Res>
    implements $OnDateCopyWith<$Res> {
  _$OnDateCopyWithImpl(this._self, this._then);

  final OnDate _self;
  final $Res Function(OnDate) _then;

/// Create a copy of RelativeTime
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? date = null,}) {
  return _then(OnDate(
null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

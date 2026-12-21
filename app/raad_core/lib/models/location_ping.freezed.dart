// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'location_ping.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LocationPing {

 String get busId; double get lat; double get lng;@JsonKey(required: true) double? get speed;@JsonKey(required: true) double? get heading; double get accuracy; String get recordedAt;
/// Create a copy of LocationPing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocationPingCopyWith<LocationPing> get copyWith => _$LocationPingCopyWithImpl<LocationPing>(this as LocationPing, _$identity);

  /// Serializes this LocationPing to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LocationPing&&(identical(other.busId, busId) || other.busId == busId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,busId,lat,lng,speed,heading,accuracy,recordedAt);

@override
String toString() {
  return 'LocationPing(busId: $busId, lat: $lat, lng: $lng, speed: $speed, heading: $heading, accuracy: $accuracy, recordedAt: $recordedAt)';
}


}

/// @nodoc
abstract mixin class $LocationPingCopyWith<$Res>  {
  factory $LocationPingCopyWith(LocationPing value, $Res Function(LocationPing) _then) = _$LocationPingCopyWithImpl;
@useResult
$Res call({
 String busId, double lat, double lng,@JsonKey(required: true) double? speed,@JsonKey(required: true) double? heading, double accuracy, String recordedAt
});




}
/// @nodoc
class _$LocationPingCopyWithImpl<$Res>
    implements $LocationPingCopyWith<$Res> {
  _$LocationPingCopyWithImpl(this._self, this._then);

  final LocationPing _self;
  final $Res Function(LocationPing) _then;

/// Create a copy of LocationPing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? busId = null,Object? lat = null,Object? lng = null,Object? speed = freezed,Object? heading = freezed,Object? accuracy = null,Object? recordedAt = null,}) {
  return _then(LocationPing(
busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double?,heading: freezed == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as double?,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LocationPing].
extension LocationPingPatterns on LocationPing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LocationPing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LocationPing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LocationPing value)  $default,){
final _that = this;
switch (_that) {
case _LocationPing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LocationPing value)?  $default,){
final _that = this;
switch (_that) {
case _LocationPing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String busId,  double lat,  double lng, @JsonKey(required: true)  double? speed, @JsonKey(required: true)  double? heading,  double accuracy,  String recordedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LocationPing() when $default != null:
return $default(_that.busId,_that.lat,_that.lng,_that.speed,_that.heading,_that.accuracy,_that.recordedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String busId,  double lat,  double lng, @JsonKey(required: true)  double? speed, @JsonKey(required: true)  double? heading,  double accuracy,  String recordedAt)  $default,) {final _that = this;
switch (_that) {
case _LocationPing():
return $default(_that.busId,_that.lat,_that.lng,_that.speed,_that.heading,_that.accuracy,_that.recordedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String busId,  double lat,  double lng, @JsonKey(required: true)  double? speed, @JsonKey(required: true)  double? heading,  double accuracy,  String recordedAt)?  $default,) {final _that = this;
switch (_that) {
case _LocationPing() when $default != null:
return $default(_that.busId,_that.lat,_that.lng,_that.speed,_that.heading,_that.accuracy,_that.recordedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LocationPing implements LocationPing {
  const _LocationPing({required this.busId, required this.lat, required this.lng, @JsonKey(required: true) required this.speed, @JsonKey(required: true) required this.heading, required this.accuracy, required this.recordedAt});
  factory _LocationPing.fromJson(Map<String, dynamic> json) => _$LocationPingFromJson(json);

@override final  String busId;
@override final  double lat;
@override final  double lng;
@override@JsonKey(required: true) final  double? speed;
@override@JsonKey(required: true) final  double? heading;
@override final  double accuracy;
@override final  String recordedAt;

/// Create a copy of LocationPing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocationPingCopyWith<_LocationPing> get copyWith => __$LocationPingCopyWithImpl<_LocationPing>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LocationPingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LocationPing&&(identical(other.busId, busId) || other.busId == busId)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.heading, heading) || other.heading == heading)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.recordedAt, recordedAt) || other.recordedAt == recordedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,busId,lat,lng,speed,heading,accuracy,recordedAt);

@override
String toString() {
  return 'LocationPing(busId: $busId, lat: $lat, lng: $lng, speed: $speed, heading: $heading, accuracy: $accuracy, recordedAt: $recordedAt)';
}


}

/// @nodoc
abstract mixin class _$LocationPingCopyWith<$Res> implements $LocationPingCopyWith<$Res> {
  factory _$LocationPingCopyWith(_LocationPing value, $Res Function(_LocationPing) _then) = __$LocationPingCopyWithImpl;
@override @useResult
$Res call({
 String busId, double lat, double lng,@JsonKey(required: true) double? speed,@JsonKey(required: true) double? heading, double accuracy, String recordedAt
});




}
/// @nodoc
class __$LocationPingCopyWithImpl<$Res>
    implements _$LocationPingCopyWith<$Res> {
  __$LocationPingCopyWithImpl(this._self, this._then);

  final _LocationPing _self;
  final $Res Function(_LocationPing) _then;

/// Create a copy of LocationPing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? busId = null,Object? lat = null,Object? lng = null,Object? speed = freezed,Object? heading = freezed,Object? accuracy = null,Object? recordedAt = null,}) {
  return _then(_LocationPing(
busId: null == busId ? _self.busId : busId // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double?,heading: freezed == heading ? _self.heading : heading // ignore: cast_nullable_to_non_nullable
as double?,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double,recordedAt: null == recordedAt ? _self.recordedAt : recordedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

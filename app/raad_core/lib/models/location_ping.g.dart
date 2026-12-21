// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_ping.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LocationPing _$LocationPingFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['speed', 'heading']);
  return _LocationPing(
    busId: json['busId'] as String,
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
    speed: (json['speed'] as num?)?.toDouble(),
    heading: (json['heading'] as num?)?.toDouble(),
    accuracy: (json['accuracy'] as num).toDouble(),
    recordedAt: json['recordedAt'] as String,
  );
}

Map<String, dynamic> _$LocationPingToJson(_LocationPing instance) =>
    <String, dynamic>{
      'busId': instance.busId,
      'lat': instance.lat,
      'lng': instance.lng,
      'speed': instance.speed,
      'heading': instance.heading,
      'accuracy': instance.accuracy,
      'recordedAt': instance.recordedAt,
    };

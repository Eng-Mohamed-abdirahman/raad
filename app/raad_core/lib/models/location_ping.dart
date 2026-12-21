import 'package:freezed_annotation/freezed_annotation.dart';

part 'location_ping.freezed.dart';
part 'location_ping.g.dart';

/// One GPS fix sent by a driver or received by a viewer.
@freezed
abstract class LocationPing with _$LocationPing {
  const factory LocationPing({
    required String busId,
    required double lat,
    required double lng,
    @JsonKey(required: true) required double? speed,
    @JsonKey(required: true) required double? heading,
    required double accuracy,
    required String recordedAt,
  }) = _LocationPing;

  factory LocationPing.fromJson(Map<String, dynamic> json) =>
      _$LocationPingFromJson(json);
}

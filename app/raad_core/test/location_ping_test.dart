import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:raad_core/raad_core.dart';

void main() {
  const payload = <String, dynamic>{
    'busId': 'bus-42',
    'lat': 2.0469,
    'lng': 45.3182,
    'speed': null,
    'heading': null,
    'accuracy': 5,
    'recordedAt': '2026-12-21T08:00:00.123456Z',
  };

  test(
    'round-trips the socket payload without changing its keys or timestamp',
    () {
      final ping = LocationPing.fromJson(payload);
      expect(ping.toJson(), payload);

      final measured = {...payload, 'speed': 0, 'heading': 360};
      expect(LocationPing.fromJson(measured).toJson(), measured);
    },
  );

  test('requires the nullable keys in incoming JSON', () {
    for (final field in ['speed', 'heading']) {
      final incomplete = Map.of(payload)..remove(field);
      expect(
        () => LocationPing.fromJson(incomplete),
        throwsA(isA<MissingRequiredKeysException>()),
      );
    }
  });
}

import assert from 'node:assert/strict';
import { test } from 'node:test';
import { LocationPing } from '../src/schemas/location.ts';
import { busRoom } from '../src/socket.ts';

const ping = {
  busId: 'bus-42',
  lat: 2.0469,
  lng: 45.3182,
  speed: null,
  heading: null,
  accuracy: 5,
  recordedAt: '2026-12-21T08:00:00.123456Z',
};

test('accepts a GPS fix with unavailable speed and heading', () => {
  assert.deepEqual(LocationPing.parse(ping), ping);
  assert.deepEqual(LocationPing.parse({ ...ping, speed: 0, heading: 360 }), {
    ...ping,
    speed: 0,
    heading: 360,
  });
});

test('rejects latitude outside the valid range', () => {
  const result = LocationPing.safeParse({ ...ping, lat: 200 });
  assert.equal(result.success, false);
  assert.deepEqual(
    result.error?.issues.map(({ path }) => path),
    [['lat']],
  );
});

test('requires the speed and heading keys even when their values are unavailable', () => {
  assert.equal(LocationPing.safeParse({ ...ping, speed: undefined }).success, false);
  assert.equal(LocationPing.safeParse({ ...ping, heading: undefined }).success, false);
});

test('uses a separate room for each bus', () => {
  assert.equal(busRoom(ping.busId), 'bus:bus-42');
  assert.notEqual(busRoom(ping.busId), busRoom('bus-43'));
});

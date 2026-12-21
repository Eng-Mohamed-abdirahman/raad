import { once } from 'node:events';
import { createServer } from 'node:http';
import { busRoom, type LocationPing } from '@raad/shared';
import mongoose from 'mongoose';
import { Server } from 'socket.io';
import { io as connect, type Socket } from 'socket.io-client';
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest';
import { BusModel } from '../src/modules/buses/bus.model.js';
import { ensurePingHistoryCollection, getTrackForBus } from '../src/modules/pings/ping-history.js';
import { registerLocationHandlers } from '../src/sockets/location.js';
import { useTestDatabase } from './helpers/database.js';

const cache = vi.hoisted(() => {
  const hashes = new Map<string, Record<string, string>>();
  return {
    enabled: false,
    hashes,
    client: {
      status: 'ready',
      hgetall: vi.fn(async (key: string) => hashes.get(key) ?? {}),
      hset: vi.fn(async (key: string, hash: Record<string, string>) => {
        hashes.set(key, hash);
        return Object.keys(hash).length;
      }),
    },
  };
});

vi.mock('../src/lib/databases.js', () => ({
  getRedis: () => (cache.enabled ? cache.client : undefined),
}));

describe('live driver locations', () => {
  useTestDatabase();

  beforeAll(async () => {
    // Scheduling two initializers also exercises creation when startup overlaps.
    await Promise.all([ensurePingHistoryCollection(), ensurePingHistoryCollection()]);
  });

  let server: Server;
  let drain: ReturnType<typeof registerLocationHandlers>;
  let url: string;
  const clients: Socket[] = [];

  beforeEach(async () => {
    cache.enabled = false;
    cache.hashes.clear();
    vi.clearAllMocks();
    const http = createServer();
    server = new Server(http);
    drain = registerLocationHandlers(server);
    await once(http.listen(0, '127.0.0.1'), 'listening');
    const address = http.address();
    if (!address || typeof address === 'string') throw new Error('Expected a TCP listener');
    url = `http://127.0.0.1:${address.port}`;
  });

  afterEach(async () => {
    for (const client of clients.splice(0)) client.disconnect();
    await server.close();
    await drain();
  });

  async function connectClient(): Promise<Socket> {
    const socket = connect(url, { transports: ['websocket'], reconnection: false });
    clients.push(socket);
    await new Promise<void>((resolve, reject) => {
      socket.once('connect', resolve);
      socket.once('connect_error', reject);
    });
    return socket;
  }

  async function join(socket: Socket, busId: string): Promise<void> {
    socket.emit('bus:join', busId);
    await vi.waitFor(() => {
      const peers = server.sockets.adapter.rooms.get(busRoom(busId));
      expect(peers).toContain(socket.id);
    });
  }

  function receivePing(socket: Socket): Promise<LocationPing> {
    return new Promise((resolve, reject) => {
      const timeout = setTimeout(() => {
        socket.off('bus:location', receive);
        reject(new Error('The viewer did not receive a location within 1 second'));
      }, 1000);
      function receive(ping: LocationPing) {
        clearTimeout(timeout);
        resolve(ping);
      }
      socket.once('bus:location', receive);
    });
  }

  function pingFor(busId: string): LocationPing {
    return {
      busId,
      lat: 2.0469,
      lng: 45.3182,
      speed: null,
      heading: null,
      accuracy: 100,
      recordedAt: new Date().toISOString(),
    };
  }

  it.each([false, true])('broadcasts, saves, and replays the ping (Redis: %s)', async (redis) => {
    cache.enabled = redis;
    const bus = await BusModel.create({ plateNumber: 'BUS-1', capacity: 40 });
    const otherBus = await BusModel.create({ plateNumber: 'BUS-2', capacity: 40 });
    const ping = pingFor(String(bus._id));
    const [driver, viewer, otherViewer] = await Promise.all([
      connectClient(),
      connectClient(),
      connectClient(),
    ]);
    const crossRoom = vi.fn();
    otherViewer.on('bus:location', crossRoom);
    await Promise.all([join(viewer, ping.busId), join(otherViewer, String(otherBus._id))]);

    const broadcast = receivePing(viewer);
    driver.emit('driver:location', { ...ping, lat: 200 });
    driver.emit('driver:location', { ...ping, accuracy: 101 });
    driver.emit('driver:location', ping);
    await expect(broadcast).resolves.toEqual(ping);

    const lateViewer = await connectClient();
    const snapshot = receivePing(lateViewer);
    lateViewer.emit('bus:join', ping.busId);
    await expect(snapshot).resolves.toEqual(ping);
    expect(crossRoom).not.toHaveBeenCalled();

    const saved = await BusModel.findById(bus._id).lean();
    expect(saved?.lastLocation).toEqual({ type: 'Point', coordinates: [ping.lng, ping.lat] });
    expect(saved?.lastSeenAt).toEqual(new Date(ping.recordedAt));
    const recordedAt = new Date(ping.recordedAt);
    const track = await getTrackForBus(ping.busId, recordedAt, recordedAt);
    expect(track).toEqual([
      expect.objectContaining({
        meta: { busId: bus._id, tripId: null },
        recordedAt,
        location: { type: 'Point', coordinates: [ping.lng, ping.lat] },
        speed: null,
        heading: null,
        accuracy: 100,
      }),
    ]);
    if (redis) {
      expect(cache.client.hset).toHaveBeenCalledExactlyOnceWith(`${busRoom(ping.busId)}:last`, {
        ...ping,
        lat: String(ping.lat),
        lng: String(ping.lng),
        accuracy: '100',
        speed: 'null',
        heading: 'null',
      });
    }
  });

  it('keeps the newest fix and stops emitting to viewers after they leave', async () => {
    const bus = await BusModel.create({ plateNumber: 'BUS-3', capacity: 40 });
    const latest = pingFor(String(bus._id));
    const [driver, viewer] = await Promise.all([connectClient(), connectClient()]);
    await join(viewer, latest.busId);

    const initial = receivePing(viewer);
    driver.emit('driver:location', latest);
    await expect(initial).resolves.toEqual(latest);

    const afterLeave = vi.fn();
    viewer.on('bus:location', afterLeave);
    viewer.emit('bus:leave', latest.busId);
    await vi.waitFor(() => {
      expect(server.sockets.adapter.rooms.has(busRoom(latest.busId))).toBe(false);
    });

    const laterViewer = await connectClient();
    const replay = receivePing(laterViewer);
    laterViewer.emit('bus:join', latest.busId);
    await expect(replay).resolves.toEqual(latest);

    const firstTime = Date.parse(latest.recordedAt);
    const late = { ...latest, recordedAt: new Date(firstTime - 1000).toISOString() };
    const next = { ...latest, recordedAt: new Date(firstTime + 1000).toISOString() };
    const nextBroadcast = receivePing(laterViewer);
    driver.emit('driver:location', late);
    driver.emit('driver:location', late);
    driver.emit('driver:location', next);
    await expect(nextBroadcast).resolves.toEqual(next);
    expect(afterLeave).not.toHaveBeenCalled();

    await drain();
    const track = await getTrackForBus(
      latest.busId,
      new Date(late.recordedAt),
      new Date(next.recordedAt),
    );
    expect(track.map(({ recordedAt }) => recordedAt.toISOString())).toEqual([
      late.recordedAt,
      latest.recordedAt,
      next.recordedAt,
    ]);
    const restricted = await getTrackForBus(
      latest.busId,
      new Date(firstTime),
      new Date(firstTime + 500),
    );
    expect(restricted.map(({ recordedAt }) => recordedAt.toISOString())).toEqual([
      latest.recordedAt,
    ]);
  });

  it('configures the time-series collection and its 60-day retention', async () => {
    const info = await mongoose.connection.db
      ?.listCollections({ name: 'pings' }, { nameOnly: false })
      .next();
    expect(info).toMatchObject({
      type: 'timeseries',
      options: {
        timeseries: { timeField: 'recordedAt', metaField: 'meta', granularity: 'seconds' },
        expireAfterSeconds: 5_184_000,
      },
    });
  });
});

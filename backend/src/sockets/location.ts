import {
  busRoom,
  LocationPing,
  ObjectId,
  type ClientToServerEvents,
  type ServerToClientEvents,
} from '@raad/shared';
import type { Server } from 'socket.io';
import { getRedis } from '../lib/databases.js';
import { logger } from '../lib/logger.js';
import { BusModel } from '../modules/buses/bus.model.js';
import { recordPingHistory } from '../modules/pings/ping-history.js';

const MAX_ACCURACY_METRES = 100;

async function getBusLocation(busId: string) {
  return BusModel.findById(busId, 'lastLocation lastSeenAt lastLocationReading').lean();
}

async function getCachedPing(busId: string): Promise<LocationPing | undefined> {
  const redis = getRedis();
  if (redis?.status !== 'ready') return;

  try {
    const data = await redis.hgetall(`${busRoom(busId)}:last`);
    if (data.busId !== busId) return;

    const ping = LocationPing.safeParse({
      ...data,
      lat: Number(data.lat),
      lng: Number(data.lng),
      speed: data.speed === 'null' ? null : Number(data.speed),
      heading: data.heading === 'null' ? null : Number(data.heading),
      accuracy: Number(data.accuracy),
    });
    if (ping.success) return ping.data;
  } catch (err) {
    logger.warn({ err, busId }, 'Could not read latest location from Redis');
  }
}

async function cachePing(ping: LocationPing): Promise<void> {
  const redis = getRedis();
  if (redis?.status !== 'ready') return;

  try {
    await redis.hset(`${busRoom(ping.busId)}:last`, {
      busId: ping.busId,
      lat: String(ping.lat),
      lng: String(ping.lng),
      speed: String(ping.speed),
      heading: String(ping.heading),
      accuracy: String(ping.accuracy),
      recordedAt: ping.recordedAt,
    });
  } catch (err) {
    logger.warn({ err, busId: ping.busId }, 'Could not cache latest location in Redis');
  }
}

async function persistPing(ping: LocationPing): Promise<void> {
  const lastSeenAt = new Date(ping.recordedAt);
  await BusModel.updateOne(
    {
      _id: ping.busId,
      $or: [{ lastSeenAt: null }, { lastSeenAt: { $lt: lastSeenAt } }],
    },
    {
      $set: {
        lastLocation: { type: 'Point', coordinates: [ping.lng, ping.lat] },
        lastSeenAt,
        lastLocationReading: {
          speed: ping.speed,
          heading: ping.heading,
          accuracy: ping.accuracy,
          recordedAt: ping.recordedAt,
        },
      },
    },
  );
}

function storedPing(
  busId: string,
  bus: NonNullable<Awaited<ReturnType<typeof getBusLocation>>>,
): LocationPing | undefined {
  const reading = bus.lastLocationReading;
  const [lng, lat] = bus.lastLocation?.coordinates ?? [];
  if (!reading || lng === undefined || lat === undefined) return;

  return {
    busId,
    lng,
    lat,
    speed: reading.speed ?? null,
    heading: reading.heading ?? null,
    accuracy: reading.accuracy,
    recordedAt: reading.recordedAt,
  };
}

/** Registers location events and returns a drain function for server shutdown. */
export function registerLocationHandlers(io: Server<ClientToServerEvents, ServerToClientEvents>) {
  const pending = new Map<string, Promise<void>>();

  async function broadcastLatestPing(ping: LocationPing, savedAt: number) {
    const recordedAt = Date.parse(ping.recordedAt);
    if (recordedAt <= savedAt) return;

    const cached = await getCachedPing(ping.busId);
    if (cached && Date.parse(cached.recordedAt) >= recordedAt) {
      // A retry can complete a Mongo write that previously failed after emission.
      if (Date.parse(cached.recordedAt) > savedAt) return cached;
      return;
    }

    await cachePing(ping);
    io.to(busRoom(ping.busId)).emit('bus:location', ping);
    return ping;
  }

  // Serialize each bus independently so reconnects and overlapping pings cannot
  // broadcast an older position after a newer one on this server.
  function enqueue(busId: string, work: () => Promise<void>): void {
    const task = (pending.get(busId) ?? Promise.resolve()).then(work).catch((err: unknown) => {
      logger.error({ err, busId }, 'Bus location operation failed');
    });
    pending.set(busId, task);
    void task.then(() => {
      if (pending.get(busId) === task) pending.delete(busId);
    });
  }

  io.on('connection', (socket) => {
    socket.on('driver:location', (raw: unknown) => {
      const result = LocationPing.safeParse(raw);
      if (!result.success || !ObjectId.safeParse(result.data.busId).success) {
        logger.warn({ socketId: socket.id }, 'Invalid driver location ping');
        return;
      }
      if (result.data.accuracy > MAX_ACCURACY_METRES) return;

      const ping = { ...result.data, busId: result.data.busId.toLowerCase() };
      enqueue(ping.busId, async () => {
        const bus = await getBusLocation(ping.busId);
        if (!bus) return;
        const latest = await broadcastLatestPing(ping, bus.lastSeenAt?.getTime() ?? -Infinity);

        // Save valid late arrivals for replay even when they cannot move the live marker.
        await Promise.all([
          recordPingHistory(ping).catch((err: unknown) => {
            logger.error({ err, busId: ping.busId }, 'Could not store driver ping history');
          }),
          latest &&
            persistPing(latest).catch((err: unknown) => {
              logger.error({ err, busId: ping.busId }, 'Could not store latest bus location');
            }),
        ]);
      });
    });

    socket.on('bus:join', (raw: unknown) => {
      const id = ObjectId.safeParse(raw);
      if (!id.success) return;
      const busId = id.data.toLowerCase();

      enqueue(busId, async () => {
        if (!socket.connected) return;
        const bus = await getBusLocation(busId);
        if (!bus || !socket.connected) return;

        await socket.join(busRoom(busId));
        const cached = await getCachedPing(busId);
        const savedAt = bus.lastSeenAt?.getTime() ?? -Infinity;
        const latest =
          cached && Date.parse(cached.recordedAt) >= savedAt ? cached : storedPing(busId, bus);
        if (latest && socket.connected) socket.emit('bus:location', latest);
      });
    });

    socket.on('bus:leave', (raw: unknown) => {
      const id = ObjectId.safeParse(raw);
      if (!id.success) return;
      const busId = id.data.toLowerCase();
      enqueue(busId, async () => {
        await socket.leave(busRoom(busId));
      });
    });
  });

  return () => Promise.all(pending.values());
}

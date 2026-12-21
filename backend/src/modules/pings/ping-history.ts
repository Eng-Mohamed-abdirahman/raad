import type { LocationPing } from '@raad/shared';
import mongoose, { mongo } from 'mongoose';

const COLLECTION = 'pings';
const RETENTION_SECONDS = 60 * 24 * 60 * 60;
const timeSeries = { timeField: 'recordedAt', metaField: 'meta', granularity: 'seconds' } as const;

interface PingMeasurement {
  meta: { busId: mongo.ObjectId; tripId: mongo.ObjectId | null };
  recordedAt: Date;
  location: { type: 'Point'; coordinates: [number, number] };
  speed: number | null;
  heading: number | null;
  accuracy: number;
}

function database(): mongo.Db {
  const db = mongoose.connection.db;
  if (!db) throw new Error('MongoDB must be connected before accessing ping history');
  return db;
}

/** Creates the archive at startup, or verifies the configured collection already exists. */
export async function ensurePingHistoryCollection(): Promise<void> {
  const db = database();
  const collections = () => db.listCollections({ name: COLLECTION }, { nameOnly: false }).next();
  let existing = await collections();
  if (!existing) {
    try {
      await db.createCollection(COLLECTION, {
        timeseries: timeSeries,
        expireAfterSeconds: RETENTION_SECONDS,
      });
    } catch (error) {
      if (!(error instanceof mongo.MongoServerError) || error.code !== 48) throw error;
      // Another server may have created the collection between list and create.
      existing = await collections();
      if (!existing) throw error;
    }
  }

  if (existing) {
    const options = existing.options as mongo.CreateCollectionOptions | undefined;
    if (
      existing.type !== 'timeseries' ||
      options?.timeseries?.timeField !== timeSeries.timeField ||
      options.timeseries.metaField !== timeSeries.metaField ||
      options.timeseries.granularity !== timeSeries.granularity ||
      options.expireAfterSeconds !== RETENTION_SECONDS
    ) {
      throw new Error(
        'Expected pings to be a recordedAt/meta time-series collection with 60-day expiry',
      );
    }
  }

  await db.collection(COLLECTION).createIndex({ 'meta.busId': 1, recordedAt: 1 });
}

export async function recordPingHistory(ping: LocationPing): Promise<void> {
  const collection = database().collection<PingMeasurement>(COLLECTION);
  const meta = { busId: new mongo.ObjectId(ping.busId), tripId: null };
  const measurement: Omit<PingMeasurement, 'meta'> = {
    recordedAt: new Date(ping.recordedAt),
    location: { type: 'Point', coordinates: [ping.lng, ping.lat] },
    speed: ping.speed,
    heading: ping.heading,
    accuracy: ping.accuracy,
  };

  // Socket writes for one bus are serialized. Skip a retried reading while
  // still storing distinct fixes that have the same BSON millisecond timestamp.
  const duplicate = await collection.findOne(
    { 'meta.busId': meta.busId, 'meta.tripId': meta.tripId, ...measurement },
    { projection: { _id: 1 } },
  );
  if (!duplicate) await collection.insertOne({ meta, ...measurement });
}

/** Returns one bus's fixes in time order, including both range bounds. */
export function getTrackForBus(busId: string, from: Date, to: Date) {
  return database()
    .collection<PingMeasurement>(COLLECTION)
    .find({ 'meta.busId': new mongo.ObjectId(busId), recordedAt: { $gte: from, $lte: to } })
    .sort({ recordedAt: 1 })
    .toArray();
}

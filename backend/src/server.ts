import { once } from 'node:events';
import { createServer } from 'node:http';
import type { ClientToServerEvents, ServerToClientEvents } from '@raad/shared';
import { Server } from 'socket.io';
import { createApp } from './app.js';
import { env } from './config/env.js';
import { connectDatabases, disconnectDatabases } from './lib/databases.js';
import { logger } from './lib/logger.js';
import { ensurePingHistoryCollection } from './modules/pings/ping-history.js';
import { registerLocationHandlers } from './sockets/location.js';

const app = createApp();
const httpServer = createServer(app);

export const io = new Server<ClientToServerEvents, ServerToClientEvents>(httpServer, {
  cors: { origin: env.CORS_ORIGINS },
});

// Phase 1 uses test data. Enable production location events with socket auth and
// bus permissions in P2-06.
const drainLocationHandlers =
  env.NODE_ENV === 'production' ? undefined : registerLocationHandlers(io);

io.on('connection', (socket) => {
  logger.debug({ socketId: socket.id }, 'Socket connected');
  socket.on('disconnect', (reason) => {
    logger.debug({ socketId: socket.id, reason }, 'Socket disconnected');
  });
});

const SHUTDOWN_DRAIN_MS = 10_000;
let stopping = false;

async function start(): Promise<void> {
  await connectDatabases();
  if (stopping) return;
  await ensurePingHistoryCollection();
  if (stopping) return;

  await once(httpServer.listen(env.PORT), 'listening');
  logger.info({ port: env.PORT }, 'Raad API listening');
}

const startup = start();

async function shutdown(signal: string): Promise<void> {
  if (stopping) return;
  stopping = true;
  logger.info({ signal }, 'Shutting down');

  // Let startup finish acquiring database connections before closing them.
  await startup.catch(() => undefined);

  // Socket.IO closes its connections and the shared HTTP listener. Allow active
  // HTTP requests to finish before closing the databases they may be using.
  const drainTimeout = setTimeout(() => {
    logger.warn('HTTP drain timed out; closing remaining connections');
    httpServer.closeAllConnections();
  }, SHUTDOWN_DRAIN_MS).unref();

  try {
    try {
      await io.close();
      await drainLocationHandlers?.();
    } finally {
      clearTimeout(drainTimeout);
      await disconnectDatabases();
    }
    logger.info('Raad API stopped');
  } catch (error) {
    logger.error({ err: error }, 'Failed to shut down Raad API');
    process.exitCode = 1;
  }
}

void startup.catch((error: unknown) => {
  logger.fatal({ err: error }, 'Failed to start Raad API');
  process.exitCode = 1;
  return shutdown('startup failure');
});

process.on('SIGINT', () => void shutdown('SIGINT'));
process.on('SIGTERM', () => void shutdown('SIGTERM'));

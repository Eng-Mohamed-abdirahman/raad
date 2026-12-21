import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { createApp } from '../src/app.js';

describe('GET /health', () => {
  it('returns ok and the process uptime in seconds', async () => {
    const res = await request(createApp()).get('/health');
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ ok: true, uptime: expect.any(Number) });
    expect(res.body.uptime).toBeGreaterThanOrEqual(0);
    expect(res.body.uptime).toBeLessThanOrEqual(process.uptime());
  });

  it('sends the CORS header for the configured dashboard origin only', async () => {
    const app = createApp();
    const allowed = await request(app).get('/health').set('Origin', 'http://localhost:3000');
    expect(allowed.headers['access-control-allow-origin']).toBe('http://localhost:3000');

    const other = await request(app).get('/health').set('Origin', 'https://example.com');
    expect(other.headers['access-control-allow-origin']).toBeUndefined();
  });
});

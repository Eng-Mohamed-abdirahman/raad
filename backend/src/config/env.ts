import { z } from 'zod';
import 'dotenv/config';

const BrowserOrigin = z
  .url({ protocol: /^https?$/ })
  .refine((value) => {
    const url = new URL(value);
    return url.href === `${url.origin}/`;
  }, 'Use an HTTP(S) origin without credentials, a path, or query parameters')
  .transform((value) => new URL(value).origin);

const EnvSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().int().positive().default(4000),
  LOG_LEVEL: z.enum(['fatal', 'error', 'warn', 'info', 'debug', 'trace']).default('info'),
  CORS_ORIGINS: z
    .string()
    .default('http://localhost:3000')
    .transform((value) => value.split(',').map((origin) => origin.trim()))
    .pipe(z.array(BrowserOrigin)),
  MONGODB_URI: z.url({
    protocol: /^mongodb(?:\+srv)?$/,
    error: 'Set MONGODB_URI to a mongodb:// or mongodb+srv:// URL (see backend/.env.example)',
  }),
  REDIS_URL: z
    .url({
      protocol: /^rediss?$/,
      error: 'Set REDIS_URL to a redis:// or rediss:// URL, or leave it unset',
    })
    .optional(),
  /** Signs admin login tokens. At least 32 random characters. */
  JWT_SECRET: z.string().min(32),
});

export type Env = z.infer<typeof EnvSchema>;

/** Validated environment. The process exits at startup if a variable is invalid. */
export const env: Env = EnvSchema.parse(process.env);

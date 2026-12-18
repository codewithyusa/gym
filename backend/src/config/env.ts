import 'dotenv/config';
import { z } from 'zod';

const schema = z
  .object({
    NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
    PORT: z.coerce.number().default(8080),
    DATABASE_URL: z.string().min(1),
    JWT_ACCESS_SECRET: z.string().min(16),
    JWT_REFRESH_SECRET: z.string().min(16),
    CLIENT_URL: z.string().default('*'),
  })
  .superRefine((e, ctx) => {
    if (e.NODE_ENV !== 'production') return;

    const fail = (path: string, message: string) =>
      ctx.addIssue({ code: 'custom', path: [path], message });

    for (const key of ['JWT_ACCESS_SECRET', 'JWT_REFRESH_SECRET'] as const) {
      const v = e[key];
      if (v.length < 32) fail(key, 'must be at least 32 characters in production');
      if (/change-me|replace-with|yusagym/i.test(v)) fail(key, 'looks like a placeholder secret');
    }
    if (e.JWT_ACCESS_SECRET === e.JWT_REFRESH_SECRET) {
      fail('JWT_REFRESH_SECRET', 'must differ from JWT_ACCESS_SECRET');
    }
    if (e.CLIENT_URL.trim() === '*') {
      fail('CLIENT_URL', 'must not be * in production');
    }
  });

export const env = schema.parse(process.env);